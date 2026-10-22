IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_trip' AND SCHEMA_NAME(schema_id) = 'dbo')
BEGIN
    DECLARE @StartValue BIGINT = ISNULL((SELECT MAX(row_id) + 1 FROM dbo.tbl_trip), 1);
    DECLARE @CreateSeqSql NVARCHAR(MAX) =
        N'CREATE SEQUENCE dbo.seq_trip AS INT START WITH ' + CAST(@StartValue AS NVARCHAR(30)) + N' INCREMENT BY 1;';

    EXEC sp_executesql @CreateSeqSql;
END
GO

DECLARE @OwnedVehicleType INT;

SELECT TOP 1 @OwnedVehicleType = row_id
FROM dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
WHERE elm_ref = 'OWNED';

;WITH CurrentOpenTrip AS
(
    SELECT
        t.row_id,
        TRY_CONVERT(INT, t.vehicle_no) AS vehicle_row_id,
        ROW_NUMBER() OVER (
            PARTITION BY TRY_CONVERT(INT, t.vehicle_no)
            ORDER BY t.createDate DESC, t.row_id DESC
        ) AS row_num
    FROM dbo.tbl_trip t WITH (NOLOCK)
    WHERE ISNULL(t.is_final_close, 0) = 0
      AND TRY_CONVERT(INT, t.vehicle_no) IS NOT NULL
)
UPDATE vm
SET row_id2trip = cot.row_id
FROM dbo.tbl_vehicle_master vm
    JOIN CurrentOpenTrip cot
        ON cot.vehicle_row_id = vm.row_id
       AND cot.row_num = 1
WHERE vm.vehicle_ownership2app_elm = @OwnedVehicleType
  AND (
        vm.row_id2trip IS NULL
        OR NOT EXISTS (
            SELECT 1
            FROM dbo.tbl_trip ptr WITH (NOLOCK)
            WHERE ptr.row_id = vm.row_id2trip
              AND ISNULL(ptr.is_final_close, 0) = 0
        )
      );

DECLARE @NewTrips TABLE
(
    vehicle_row_id NVARCHAR(50),
    trip_row_id INT
);

INSERT INTO dbo.tbl_trip
(
    row_id,
    vehicle_no,
    is_final_close,
    is_terminated,
    createDate
)
OUTPUT inserted.vehicle_no, inserted.row_id
INTO @NewTrips(vehicle_row_id, trip_row_id)
SELECT
    NEXT VALUE FOR dbo.seq_trip,
    CAST(vm.row_id AS NVARCHAR(50)),
    0,
    0,
    GETDATE()
FROM dbo.tbl_vehicle_master vm
WHERE vm.vehicle_ownership2app_elm = @OwnedVehicleType
  AND (
        vm.row_id2trip IS NULL
        OR NOT EXISTS (
            SELECT 1
            FROM dbo.tbl_trip ptr WITH (NOLOCK)
            WHERE ptr.row_id = vm.row_id2trip
              AND ISNULL(ptr.is_final_close, 0) = 0
        )
      );

UPDATE vm
SET row_id2trip = nt.trip_row_id
FROM dbo.tbl_vehicle_master vm
    JOIN @NewTrips nt
        ON TRY_CONVERT(INT, nt.vehicle_row_id) = vm.row_id;
GO
