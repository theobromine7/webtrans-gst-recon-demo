IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_state_zone_head'
)
BEGIN
create table tbl_state_zone_head (
row_id int,
Title varchar(200),
customer2bus_cust int,
create_date datetime,
modify_date datetime,
create_user varchar(50),
modify_user varchar(50)

)
end
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_state_zone_details'
)
BEGIN

create table tbl_state_zone_details (
row_id int,
state_zone2state_zone_head int,
state2State int,

)
end

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_city_zone_head'
)
BEGIN
create table tbl_city_zone_head (
row_id int,
Title varchar(200),
customer2bus_cust int,
create_date datetime,
modify_date datetime,
create_user varchar(50),
modify_user varchar(50)

)
end

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_city_zone_details'
)
BEGIN
create table tbl_city_zone_details (
row_id int,
city_zone2city_zone_head int,
city2city int
)
end
--create table tbl_contract_head(
--row_id int,
--contract_id varchar(50),
--customer2bus_cust int,
--[description] varchar(100),
--[start_date] datetime,
--end_date datetime,
--create_date datetime,
--modify_date datetime,
--create_user varchar(50),
--modify_user varchar(50)
--)

--create table tbl_contract_details(
--row_id int,
--contract_id2contract_head int,
--geo_scope2app_elm int,
--from_location int,
--to_location int,
--transport_mode2app_elm int,
--charge2charge_head int,
--km_start int,
--km_end int,
--weight_start int,
--weight_end int,
--charge_unit2app_elm int,
--charge_apply_type2app_elm int,
--rate_amount float,
--consignor2bus_cust int,
--consignee2bus_cust int	

--)

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contract_head'
)
BEGIN
CREATE TABLE [dbo].[tbl_contract_head](
	[row_id] [int] NULL,
	[contract_id] [varchar](50) NULL,
	[customer2bus_cust] [int] NULL,
	[description] [varchar](100) NULL,
	[start_date] [datetime] NULL,
	[end_date] [datetime] NULL,
	[create_date] [datetime] NULL,
	[modify_date] [datetime] NULL,
	[create_user] [varchar](50) NULL,
	[modify_user] [varchar](50) NULL,
	[status2app_elm] [int] NULL,
	[branch2branch] [int] NULL,
	[isselfcontract] [bit] NULL,
	[clone_rowid] [int] NULL,
	[reference_no] [varchar](100) NULL,
	[is_item] [bit] NULL,
	[is_lrtype] [bit] NULL,
	[is_pkgtype] [bit] NULL,
	[is_vehicletype] [bit] NULL,
	[is_consignor] [bit] NULL,
	[is_consignee] [bit] NULL,
	[km_slab] [bit] NULL,
	[c_status_2app_list_elm] [int] NULL,
	[ContractType_2app_list_elm] [int] NULL,
	[uploadimg_cnt] [int] NULL,
	[attachment_id] [varchar](300) NULL,
 CONSTRAINT [UQ_tbl_contract_head_sales_contract_id] UNIQUE NONCLUSTERED 
(
	[contract_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
 
end

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contract_details'
)
BEGIN
CREATE TABLE [dbo].[tbl_contract_details](
	[row_id] [int] NULL,
	[contract_id2contract_head] [int] NULL,
	[geo_scope2app_elm] [int] NULL,
	[from_location] [int] NULL,
	[to_location] [int] NULL,
	[transport_mode2app_elm] [int] NULL,
	[charge2charge_head] [int] NULL,
	[km_start] [int] NULL,
	[km_end] [int] NULL,
	[weight_start] [int] NULL,
	[weight_end] [int] NULL,
	[charge_unit2app_elm] [int] NULL,
	[charge_apply_type2app_elm] [int] NULL,
	[rate_amount] [float] NULL,
	[consignor2bus_cust] [int] NULL,
	[consignee2bus_cust] [int] NULL,
	[minimum_weight] [int] NULL,
	[Pkg_type2app_elm] [int] NULL,
	[item2item_master] [int] NULL,
	[vehicle_type2app_elm] [int] NULL,
	[lr_type2app_elm] [int] NULL,
	[minAmt] [float] NULL,
	[is_club_charges] [bit] NULL
) ON [PRIMARY]
end



--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'Pkg_type2app_elm', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'item2item_master', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'vehicle_type2app_elm', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'lr_type2app_elm', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'minAmt', @DataType   = 'float', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'clone_rowid', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'reference_no', @DataType   = 'varchar(100)', @IsNullable = 1;

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_item', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_lrtype', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_pkgtype', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_vehicletype', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_consignor', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'is_consignee', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_details', @ColumnName = 'is_club_charges', @DataType   = 'bit', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'km_slab', @DataType   = 'bit', @IsNullable = 1;

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'km_slab', @DataType   = 'bit', @IsNullable = 1;


--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'c_status_2app_list_elm', @DataType   = 'int', @IsNullable = 1;

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'ContractType_2app_list_elm', @DataType   = 'int', @IsNullable = 1;


--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_contract_head', @ColumnName = 'attachment_id', @DataType   = 'varchar(300)', @IsNullable = 1;







   