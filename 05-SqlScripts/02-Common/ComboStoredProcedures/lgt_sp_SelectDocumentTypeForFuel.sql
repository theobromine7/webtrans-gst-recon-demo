/* Fuel document picker: return only documents visible in the current trip DOC tab. */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_SelectDocumentTypeForFuel
    @DocType VARCHAR(10) = NULL,
    @nTopRows INT = 200,
    @sUserSearchText VARCHAR(30) = '',
    @sUmbrellaSearchText VARCHAR(30) = '',
    @sExcludeRowIds VARCHAR(2000) = '',
    @rtoNo VARCHAR(2000) = '',
    @TripId VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VehicleIdInt INT = NULL;
    DECLARE @TripIdInt INT = TRY_CAST(NULLIF(@TripId, '') AS INT);
    DECLARE @TripCreateDate DATETIME = NULL;
    DECLARE @IsCurrentOpenTrip BIT = 0;

    SELECT @VehicleIdInt = vm.row_id
    FROM dbo.TBL_VEHICLE_MASTER vm WITH (NOLOCK)
    WHERE vm.rto_no = NULLIF(@rtoNo, '');

    IF @TripIdInt IS NOT NULL
    BEGIN
        SELECT
            @VehicleIdInt = ISNULL(@VehicleIdInt, t.vehicle_no),
            @TripCreateDate = t.createDate
        FROM dbo.tbl_trip t WITH (NOLOCK)
        WHERE t.row_id = @TripIdInt;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.tbl_vehicle_master v WITH (NOLOCK)
            WHERE v.row_id = @VehicleIdInt
              AND v.row_id2trip = @TripIdInt
        )
            SET @IsCurrentOpenTrip = 1;
    END;

    SET @DocType = NULLIF(UPPER(LTRIM(RTRIM(ISNULL(@DocType, '')))), '');

    SELECT TOP (@nTopRows) Code, DocNo, DocType
    FROM
    (
        SELECT CAST(fm.row_id AS VARCHAR(50)) AS Code, fm.firstmile_no AS DocNo, 'FIRSTMILE' AS DocType
        FROM dbo.TBL_FIRSTMILE_HEAD fm WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'FIRSTMILE')
          AND (@VehicleIdInt IS NULL OR fm.fm_vehicle2vehicle = @VehicleIdInt)
          AND (@TripIdInt IS NULL OR fm.fm_head2trip = @TripIdInt OR
              (@IsCurrentOpenTrip = 1 AND ISNULL(fm.fm_head2trip, -1) IN (-1, 0)
               AND COALESCE(fm.createdatetime, fm.tdate, @TripCreateDate) >= ISNULL(@TripCreateDate, COALESCE(fm.createdatetime, fm.tdate, @TripCreateDate))))

        UNION ALL

        SELECT CAST(lhs.row_id AS VARCHAR(50)), lhs.lhs_no, 'LHS'
        FROM dbo.tbl_lhs_head lhs WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'LHS')
          AND ISNULL(lhs.IsExcluded, 0) = 0
          AND (@VehicleIdInt IS NULL OR lhs.veh_no2vehicle_master = @VehicleIdInt)
          AND (@TripIdInt IS NULL OR lhs.lhs_head2trip = @TripIdInt OR
              (@IsCurrentOpenTrip = 1 AND ISNULL(lhs.lhs_head2trip, -1) IN (-1, 0)
               AND COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate) >= ISNULL(@TripCreateDate, COALESCE(lhs.create_dt, lhs.entry_date, @TripCreateDate))))

        UNION ALL

        SELECT CAST(ts.row_id AS VARCHAR(50)), ts.temposheet_no, 'DRS'
        FROM dbo.TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK)
        WHERE (@DocType IS NULL OR @DocType = 'DRS')
          AND ISNULL(ts.IsExcluded, 0) = 0
          AND (@VehicleIdInt IS NULL OR ts.ts_vehicle2vehicle = @VehicleIdInt)
          AND (@TripIdInt IS NULL OR ts.ts_head2trip = @TripIdInt OR
              (@IsCurrentOpenTrip = 1 AND ISNULL(ts.ts_head2trip, -1) IN (-1, 0)
               AND COALESCE(ts.createdatetime, ts.tdate, @TripCreateDate) >= ISNULL(@TripCreateDate, COALESCE(ts.createdatetime, ts.tdate, @TripCreateDate))))
    ) AS DocumentRows
    ORDER BY DocNo DESC;
END;
GO
