IF OBJECT_ID('dbo.tbl_vehicle_master', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_vehicle_master', 'row_id2trip') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD row_id2trip INT NULL;
END
GO

IF OBJECT_ID('dbo.TBL_TEMPOSHEET_HEAD', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.TBL_TEMPOSHEET_HEAD', 'ts_head2trip') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TEMPOSHEET_HEAD ADD ts_head2trip INT NULL;
END
GO

IF OBJECT_ID('dbo.TBL_TEMPOSHEET_HEAD', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.TBL_TEMPOSHEET_HEAD', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TEMPOSHEET_HEAD ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_lhs_head', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_lhs_head', 'isFinal') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_lhs_head ADD isFinal BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_lhs_head', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_lhs_head', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_lhs_head ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_lhs_advance', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_lhs_advance', 'isFinal') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_lhs_advance ADD isFinal BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_lhs_advance', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_lhs_advance', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_lhs_advance ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_trip_empty_run', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip_empty_run', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip_empty_run ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_fuel_details', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_fuel_details', 'Doc_Type2app_list') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_fuel_details ADD Doc_Type2app_list INT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_fuel_details', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_fuel_details', 'Doc_Id') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_fuel_details ADD Doc_Id INT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_fuel_details', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_fuel_details', 'isFinal') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_fuel_details ADD isFinal BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_fuel_details', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_fuel_details', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_fuel_details ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_toll_tax_detail', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_toll_tax_detail', 'isFinal') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_toll_tax_detail ADD isFinal BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_toll_tax_detail', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_toll_tax_detail', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_toll_tax_detail ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_toll_tax_detail', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_toll_tax_detail', 'Doc_Type2app_list') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_toll_tax_detail ADD Doc_Type2app_list INT NULL;
END
GO

IF OBJECT_ID('dbo.tbl_toll_tax_detail', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_toll_tax_detail', 'Doc_Id') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_toll_tax_detail ADD Doc_Id VARCHAR(500) NULL;
END
GO

IF OBJECT_ID('dbo.TBL_TRIP_EXPENSE_DETAILS', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.TBL_TRIP_EXPENSE_DETAILS', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TRIP_EXPENSE_DETAILS ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.TBL_FIRSTMILE_CHARGES', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.TBL_FIRSTMILE_CHARGES', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_FIRSTMILE_CHARGES ADD IsExcluded BIT NULL;
END
GO

IF OBJECT_ID('dbo.TBL_TS_PURCHASE_CHARGES', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.TBL_TS_PURCHASE_CHARGES', 'IsExcluded') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TS_PURCHASE_CHARGES ADD IsExcluded BIT NULL;
END
GO

;WITH CurrentOpenTrip AS
(
    SELECT
        t.row_id,
        TRY_CONVERT(INT, t.vehicle_no) AS vehicle_no,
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
        ON cot.vehicle_no = vm.row_id
       AND cot.row_num = 1
WHERE vm.row_id2trip IS NULL;
GO
