EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='veh2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_employee_master',@ColumnName='emp2ledger',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='lhs_cloned_from',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='is_now_settle',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='driver2employee',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='bankledger2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='paymode2applist',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='chq_no',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='chq_date',@DataType='datetime2',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='trip_update2branch',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TRIP_EXPENSE_DETAILS',@ColumnName='bankledger2ledger',@DataType='int',@IsNullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='bankledger2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='payment_mode2app_elm',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='transaction_id',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='transaction_date',@DataType='datetime2',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_HEAD',@ColumnName='firstmile_no',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='lhs_head2trip',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_advance',@ColumnName='triprow_id',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_CHARGES',@ColumnName='fm_purchase_chrg2fm_head',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_HEAD',@ColumnName='fm_head2trip',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_HEAD',@ColumnName='fm_vehicle2vehicle',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_CHARGES',@ColumnName='fm_purchase_chrg2chrg_head',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='veh2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_employee_master',@ColumnName='emp2ledger',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='gps_longitude',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='gps_latitude',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='First_Location',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='remaining_distance',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='earliestETA',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TEMPOSHEET_HEAD',@ColumnName='route2localroute',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reference',@ColumnName='is_not_allow',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tds2tds_mastr',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VMASTER',@ColumnName='Trans_type2app_list',@DataType='int',@IsNullable=1;

--
exec rwf_sp_create_seq_for_table @sTableName='tbl_TRIP_EXPENSE_DETAILS', @sSeqName='seq_TRIP_EXPENSE_DETAILS';
--  lgt_sp_getTripEntityGraph 9265 
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='Doc_Type2app_list',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='doc_type2app_elm',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='Doc_Id',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='doc_no',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip_empty_run',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TEMPOSHEET_HEAD',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TRIP_EXPENSE_DETAILS',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_advance',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_FIRSTMILE_CHARGES',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TS_PURCHASE_CHARGES',@ColumnName='IsExcluded',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='isFinal',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='isFinal',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='isFinal',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_toll_tax_detail',@ColumnName='isFinal',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip_empty_run',@ColumnName='isFinal',@DataType='int',@IsNullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='cash_trans_no',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='doc_no',@DataType='varchar(200)',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_REFERENCE',@ColumnName='Ref_FromDocument',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_fuel_details',@ColumnName='cash_trans_date',@DataType='datetime2',@IsNullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='year',@DataType='varchar(200)',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_DOCUMENTS',@ColumnName='Doc_No',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_DOCUMENTS',@ColumnName='img_name',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_DOCUMENTS',@ColumnName='Doc_Remark',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_DOCUMENTS',@ColumnName='attachmentid',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_DOCUMENTS',@ColumnName='img_extension',@DataType='varchar(max)',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='attachment_id',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='uploadimg_cnt',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='document_from_date',@DataType='date',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='document_to_date ',@DataType='date',@IsNullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='parenttrip',@DataType='int',@IsNullable=1;

/* Trip Closing: KM columns and Empty Run Type dropdown master. */
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF COL_LENGTH('dbo.tbl_trip', 'start_km') IS NULL
    ALTER TABLE dbo.tbl_trip ADD start_km DECIMAL(18,2) NULL;

IF COL_LENGTH('dbo.tbl_trip', 'close_km') IS NULL
    ALTER TABLE dbo.tbl_trip ADD close_km DECIMAL(18,2) NULL;

IF COL_LENGTH('dbo.tbl_trip_empty_run', 'empty_run_type2app_elm') IS NULL
    ALTER TABLE dbo.tbl_trip_empty_run ADD empty_run_type2app_elm INT NULL;

DECLARE @ListRowId INT;
SELECT @ListRowId = row_id
FROM dbo.tbl_app_list WITH (UPDLOCK, HOLDLOCK)
WHERE list_ref = 'EMPTY_RUN_TYPE';

IF @ListRowId IS NULL
BEGIN
    SELECT @ListRowId = ISNULL(MAX(row_id), 0) + 1
    FROM dbo.tbl_app_list WITH (TABLOCKX, HOLDLOCK);

    INSERT dbo.tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    VALUES (@ListRowId, 'Empty Run Type', 'EMPTY_RUN_TYPE', GETDATE(), GETDATE());
END;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.tbl_app_list_elm
    WHERE list_elm2app_list = @ListRowId AND elm_ref = 'MARKET'
)
BEGIN
    DECLARE @MarketRowId INT;
    SELECT @MarketRowId = ISNULL(MAX(row_id), 0) + 1
    FROM dbo.tbl_app_list_elm WITH (TABLOCKX, HOLDLOCK);

    INSERT dbo.tbl_app_list_elm
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
        (@MarketRowId, 'Market', 1, 'MARKET', 1, 1, @ListRowId, GETDATE(), GETDATE());
END;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.tbl_app_list_elm
    WHERE list_elm2app_list = @ListRowId AND elm_ref = 'OTHER'
)
BEGIN
    DECLARE @OtherRowId INT;
    SELECT @OtherRowId = ISNULL(MAX(row_id), 0) + 1
    FROM dbo.tbl_app_list_elm WITH (TABLOCKX, HOLDLOCK);

    INSERT dbo.tbl_app_list_elm
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
        (@OtherRowId, 'Other', 2, 'OTHER', 0, 1, @ListRowId, GETDATE(), GETDATE());
END;

COMMIT TRANSACTION;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TRIP_EXPENSE_DETAILS',@ColumnName='Doc_Type2app_list',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_TRIP_EXPENSE_DETAILS',@ColumnName='Doc_Id',@DataType='int',@IsNullable=1;

/*
    Trip Closing expense document support.
    Keeps lhs_id2lhs_head for backward compatibility and adds the generic
    document reference used by LHS and TS/DRS expense rows.
*/
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF COL_LENGTH('dbo.TBL_TRIP_EXPENSE_DETAILS', 'Doc_Type2app_list') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TRIP_EXPENSE_DETAILS
        ADD Doc_Type2app_list int NULL;
END;

IF COL_LENGTH('dbo.TBL_TRIP_EXPENSE_DETAILS', 'Doc_Id') IS NULL
BEGIN
    ALTER TABLE dbo.TBL_TRIP_EXPENSE_DETAILS
        ADD Doc_Id int NULL;
END;
 --ALTER TABLE dbo.TBL_TRIP_EXPENSE_DETAILS
 --       ADD Doc_Id int NULL;
/* Backfill existing LHS expense rows without changing their legacy link. */
UPDATE e
SET e.Doc_Id = e.lhs_id2lhs_head
FROM dbo.TBL_TRIP_EXPENSE_DETAILS e
WHERE e.Doc_Id IS NULL
  AND e.lhs_id2lhs_head IS NOT NULL;

COMMIT TRANSACTION;
GO

