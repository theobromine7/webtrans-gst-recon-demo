IF EXISTS (
    SELECT 1
    FROM sys.all_objects
    WHERE LOWER(name) = LOWER('lgt_sp_DieselReport')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_DieselReport;
END
GO

CREATE PROCEDURE dbo.lgt_sp_DieselReport
    @sFromDate       VARCHAR(20) = NULL,
    @sToDate         VARCHAR(20) = NULL,
    @sVehicleRowId   VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @dFromDate DATE,
        @dToDate DATE,
        @dToDateExclusive DATE,
        @nVehicleRowId INT;

    SET @dFromDate = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sFromDate)), ''), 23);
    SET @dToDate = TRY_CONVERT(DATE, NULLIF(LTRIM(RTRIM(@sToDate)), ''), 23);

    IF NULLIF(LTRIM(RTRIM(@sFromDate)), '') IS NOT NULL AND @dFromDate IS NULL
    BEGIN
        RAISERROR('From Date is not a valid date.', 16, 1);
        RETURN;
    END;

    IF NULLIF(LTRIM(RTRIM(@sToDate)), '') IS NOT NULL AND @dToDate IS NULL
    BEGIN
        RAISERROR('To Date is not a valid date.', 16, 1);
        RETURN;
    END;

    IF @dFromDate IS NULL
        SET @dFromDate = DATEADD(DAY, -30, CAST(GETDATE() AS DATE));

    IF @dToDate IS NULL
        SET @dToDate = CAST(GETDATE() AS DATE);

    IF @dFromDate > @dToDate
    BEGIN
        RAISERROR('From Date cannot be later than To Date.', 16, 1);
        RETURN;
    END;

    SET @dToDateExclusive = DATEADD(DAY, 1, @dToDate);
    SET @nVehicleRowId = TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(@sVehicleRowId)), ''));

    IF NULLIF(LTRIM(RTRIM(@sVehicleRowId)), '') IS NOT NULL AND @nVehicleRowId IS NULL
    BEGIN
        RAISERROR('Vehicle filter is not a valid vehicle ID.', 16, 1);
        RETURN;
    END;

    -- Result1: one row per fuel transaction. Each document lookup is limited to one
    -- head record so document joins cannot multiply fuel quantities or amounts.
    SELECT
        ISNULL(vm.rto_no, '') AS VehicleNo,
        fd.fuel_date AS FuelDate,
        ISNULL(NULLIF(LTRIM(RTRIM(fd.ref_no)), ''), '') AS ReceiptNo,
        COALESCE(
            NULLIF(LTRIM(RTRIM(lhsDoc.lhs_no)), ''),
            NULLIF(LTRIM(RTRIM(fmDoc.firstmile_no)), ''),
            NULLIF(LTRIM(RTRIM(tsDoc.temposheet_no)), ''),
            NULLIF(LTRIM(RTRIM(fd.Doc_Id)), ''),
            NULLIF(LTRIM(RTRIM(fd.doc_no)), ''),
            ''
        ) AS DocumentNo,
        CASE
            WHEN lhsDoc.row_id IS NOT NULL THEN 'LHS'
            WHEN fmDoc.row_id IS NOT NULL THEN 'FIRSTMILE'
            WHEN tsDoc.row_id IS NOT NULL THEN 'DRS'
            WHEN appType.name LIKE 'TEMPOSHEET%' THEN 'DRS'
            WHEN UPPER(appType.name) IN ('LHS', 'FIRSTMILE', 'DRS') THEN UPPER(appType.name)
            ELSE ''
        END AS DocumentType,
        CAST(ISNULL(fd.liter, 0) AS DECIMAL(18, 2)) AS DieselFilled,
        CAST(ISNULL(fd.rate, 0) AS DECIMAL(18, 2)) AS Rate,
        CAST(ISNULL(fd.total_amount, 0) AS DECIMAL(18, 2)) AS TotalAmount,
        COALESCE(NULLIF(LTRIM(RTRIM(fuelVendor.cust_name)), ''), '') AS VendorName,
        CAST('' AS VARCHAR(200)) AS PetrolPumpName
    FROM dbo.tbl_fuel_details AS fd
    LEFT JOIN dbo.TBL_VEHICLE_MASTER AS vm
        ON vm.row_id = fd.vehicle2vehicle
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS appType
        ON appType.row_id = COALESCE(fd.Doc_Type2app_list, fd.doc_type2app_elm)
    OUTER APPLY
    (
        SELECT TOP (1)
            x.row_id,
            x.lhs_no
        FROM dbo.TBL_LHS_HEAD AS x
        WHERE x.row_id = fd.lhs_id2lhs_head
           OR x.row_id = COALESCE(
                TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.Doc_Id)), '')),
                TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.doc_no)), ''))
           )
        ORDER BY CASE WHEN x.row_id = fd.lhs_id2lhs_head THEN 0 ELSE 1 END, x.row_id
    ) AS lhsDoc
    OUTER APPLY
    (
        SELECT TOP (1) x.row_id, x.firstmile_no
        FROM dbo.TBL_FIRSTMILE_HEAD AS x
        WHERE x.row_id = COALESCE(
            TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.Doc_Id)), '')),
            TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.doc_no)), ''))
        )
        ORDER BY x.row_id
    ) AS fmDoc
    OUTER APPLY
    (
        SELECT TOP (1) x.row_id, x.temposheet_no
        FROM dbo.TBL_TEMPOSHEET_HEAD AS x
        WHERE x.row_id = COALESCE(
            TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.Doc_Id)), '')),
            TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(fd.doc_no)), ''))
        )
        ORDER BY x.row_id
    ) AS tsDoc
    LEFT JOIN dbo.TBL_BUS_CUST AS fuelVendor
        ON fuelVendor.row_id = fd.vendor2bus_cust
    WHERE fd.fuel_date >= @dFromDate
      AND fd.fuel_date < @dToDateExclusive
      AND ISNULL(fd.IsExcluded, 0) = 0
      AND (@nVehicleRowId IS NULL OR fd.vehicle2vehicle = @nVehicleRowId)
      AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.TBL_APP_LIST_ELM AS fuelType
              WHERE fuelType.row_id = fd.fuel_type2app_elm
                AND fuelType.name IS NOT NULL
                AND LTRIM(RTRIM(fuelType.name)) NOT LIKE '%DIESEL%'
          )
    ORDER BY vm.rto_no, fd.fuel_date, fd.row_id;

    -- Result2: vehicle filter options from vehicles with non-excluded diesel entries.
    SELECT DISTINCT
        vm.row_id AS VehicleRowId,
        vm.rto_no AS VehicleNo
    FROM dbo.tbl_fuel_details AS fd
    INNER JOIN dbo.TBL_VEHICLE_MASTER AS vm
        ON vm.row_id = fd.vehicle2vehicle
    WHERE ISNULL(fd.IsExcluded, 0) = 0
      AND vm.rto_no IS NOT NULL
      AND NOT EXISTS
          (
              SELECT 1
              FROM dbo.TBL_APP_LIST_ELM AS fuelType
              WHERE fuelType.row_id = fd.fuel_type2app_elm
                AND fuelType.name IS NOT NULL
                AND LTRIM(RTRIM(fuelType.name)) NOT LIKE '%DIESEL%'
          )
    ORDER BY VehicleNo;
END;
GO
