EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='veh2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_employee_master',@ColumnName='emp2ledger',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='lhs_cloned_from',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='is_now_settle',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='driver2employee',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='bankledger2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='paymode2applist',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='chq_no',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_trip',@ColumnName='chq_date',@DataType='datetime2',@IsNullable=1;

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
