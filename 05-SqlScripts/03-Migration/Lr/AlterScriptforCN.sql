
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'pod_current_branch', @DataType   = 'INT', @IsNullable = 1;

-------------------------------------------------------------------------------
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'iscnManual'
)
begin
	alter table tbl_lr_head add iscnManual bit null;
	print 'new column iscnManual added in table tbl_lr_head';
end else
	print 'new column iscnManual already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'pod_station'
)
begin
	alter table tbl_lr_head add pod_station int null;
	print 'new column pod_station added in table tbl_lr_head';
end else
	print 'new column pod_station already exists in table tbl_lr_head';

		if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'location2location'
)
begin
	alter table tbl_lr_head add location2location int null;
	print 'new column location2location added in table tbl_lr_head';
end else
	print 'new column location2location already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'business_unit2business_unit'
)
begin
	alter table tbl_lr_head add business_unit2business_unit int null;
	print 'new column business_unit2business_unit added in table tbl_lr_head';
end else
	print 'new column business_unit2business_unit already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'transporter2bus_cust'
)
begin
	alter table tbl_lr_head add transporter2bus_cust int null;
	print 'new column transporter2bus_cust added in table tbl_lr_head';
end else
	print 'new column transporter2bus_cust already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'tarrif_type2App_elm'
)
begin
	alter table tbl_lr_head add tarrif_type2App_elm int null;
	print 'new column tarrif_type2App_elm added in table tbl_lr_head';
end else
	print 'new column tarrif_type2App_elm already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'movement_type2App_elm'
)
begin
	alter table tbl_lr_head add movement_type2App_elm int null;
	print 'new column movement_type2App_elm added in table tbl_lr_head';
end else
	print 'new column movement_type2App_elm already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'customer2bus_cust'
)
begin
	alter table tbl_lr_head add customer2bus_cust int null;
	print 'new column customer2bus_cust added in table tbl_lr_head';
end else
	print 'new column customer2bus_cust already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'threepl2bus_cust'
)
begin
	alter table tbl_lr_head add threepl2bus_cust int null;
	print 'new column threepl2bus_cust added in table tbl_lr_head';
end else
	print 'new column threepl2bus_cust already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'distance'
)
begin
	alter table tbl_lr_head add distance int null;
	print 'new column distance added in table tbl_lr_head';
end else
	print 'new column distance already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'is_express'
)
begin
	alter table tbl_lr_head add is_express bit null;
	print 'new column is_express added in table tbl_lr_head';
end else
	print 'new column is_express already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'is_express_transporter'
)
begin
	alter table tbl_lr_head add is_express_transporter bit null;
	print 'new column is_express_transporter added in table tbl_lr_head';
end else
	print 'new column is_express_transporter already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'buyer2contact'
)
begin
	alter table tbl_lr_head add buyer2contact int null;
	print 'new column buyer2contact added in table tbl_lr_head';
end else
	print 'new column buyer2contact already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'other_charge_remark'
)
begin
	alter table tbl_lr_head add other_charge_remark varchar(200) null;
	print 'new column other_charge_remark added in table tbl_lr_head';
end else
	print 'new column other_charge_remark already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'TotalActual_CBM'
)
begin
	alter table tbl_lr_head add TotalActual_CBM real null;
	print 'new column TotalActual_CBM added in table tbl_lr_head';
end else
	print 'new column TotalActual_CBM already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'driver_name'
)
begin
	alter table tbl_lr_head add driver_name varchar(50) null;
	print 'new column driver_name added in table tbl_lr_head';
end else
	print 'new column driver_name already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'driver_contact'
)
begin
	alter table tbl_lr_head add driver_contact varchar(50) null;
	print 'new column driver_contact added in table tbl_lr_head';
end else
	print 'new column driver_contact already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'createdBy'
)
begin
	alter table tbl_lr_head add createdBy int null;
	print 'new column createdBy added in table tbl_lr_head';
end else
	print 'new column createdBy already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'updatedBy'
)
begin
	alter table tbl_lr_head add updatedBy int null;
	print 'new column updatedBy added in table tbl_lr_head';
end else
	print 'new column updatedBy already exists in table tbl_lr_head';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LR_DETAILS'
	and   lower(a.name) = 'Actual_CBM'
)
begin
	alter table TBL_LR_DETAILS add Actual_CBM real null;
	print 'new column Actual_CBM added in table TBL_LR_DETAILS';
end else
	print 'new column Actual_CBM already exists in table TBL_LR_DETAILS';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LR_DETAILS'
	and   lower(a.name) = 'po_no'
)
begin
	alter table TBL_LR_DETAILS add po_no varchar(50) null;
	print 'new column po_no added in table TBL_LR_DETAILS';
end else
	print 'new column po_no already exists in table TBL_LR_DETAILS';

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LR_DETAILS'
	and   lower(a.name) = 'item2itemmaster'
)
begin
	alter table TBL_LR_DETAILS add item2itemmaster int null;
	print 'new column item2itemmaster added in table TBL_LR_DETAILS';
end else
	print 'new column item2itemmaster already exists in table TBL_LR_DETAILS';

	--
	
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_charges'
	and   lower(a.name) = 'createdDate'
)
begin
	alter table tbl_lr_charges add createdDate datetime2 null;
	print 'new column createdDate added in table tbl_lr_charges';
end else
	print 'new column createdDate already exists in table tbl_lr_charges';



	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'inward_id2inward_head', @DataType   = 'int', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'tarriftype_trans2app_elm', @DataType   = 'int', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'comission', @DataType   = 'Varchar(300)', @IsNullable = 1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'additional_commission', @DataType   = 'Varchar(300)', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'updatedate', @DataType   = 'datetime', @IsNullable = 1;

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'Cancel_Remark', @DataType   = 'Varchar(300)', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'franchise_ref_no', @DataType   = 'Varchar(300)', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'Volumetric_Weight', @DataType   = 'decimal', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_details', @ColumnName = 'volumetric_weight', @DataType   = 'varchar(200)', @IsNullable = 1;
 --   EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'consignor_name', @DataType   = 'Varchar(300)', @IsNullable = 1;
	--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'consignee_name', @DataType   = 'Varchar(300)', @IsNullable = 1;




	