IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[s_report_column_config]') 
    AND type = 'U'
)
BEGIN
CREATE TABLE [dbo].[s_report_column_config](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[column_config2report] [int] NOT NULL,
	[version] [int] NOT NULL,
	[active] [bit] NOT NULL,
	[column_definations] [varchar](8000) NOT NULL,
	[report_unique_column] [varchar](80) NULL,
	[comments] [varchar](8000) NULL,
	[create_date] [datetime2](7) NOT NULL,
	[modify_date] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
end
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[tbl_branch_dept]') 
    AND type = 'U'
)
BEGIN
CREATE TABLE [dbo].[tbl_branch_dept](
	[row_id] [int] NULL,
	[branch2branch] [int] NULL,
	[dept2bus_dept] [int] NULL
) ON [PRIMARY]

end
go
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[tbl_Branch_Delivery_Agent]') 
    AND type = 'U'
)
BEGIN
CREATE TABLE [dbo].[tbl_Branch_Delivery_Agent](
	[row_id] [int] NULL,
	[branch2branch] [int] NULL,
	[agent2bus_cust] [int] NULL
) ON [PRIMARY]
end
GO
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[s_report_config]') 
    AND type = 'U'
)
BEGIN
CREATE TABLE [dbo].[s_report_config](
	[row_id] [int] IDENTITY(1,1) NOT NULL,
	[report_id] [varchar](200) NOT NULL,
	[report_type] [int] NOT NULL,
	[active] [bit] NOT NULL,
	[title] [varchar](255) NOT NULL,
	[logical_sql_id] [varchar](200) NOT NULL,
	[pageload_method_name] [varchar](200) NOT NULL,
	[comments] [varchar](8000) NULL,
	[create_date] [datetime2](7) NOT NULL,
	[modify_date] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
end
GO


IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_EXCHANGE_HEAD]') 
    AND type = 'U'
)
BEGIN

CREATE TABLE [dbo].[TBL_EXCHANGE_HEAD](
	[row_id] [int] NOT NULL,
	[exchange_no] [varchar](50) NULL,
	[ex_created_date] [datetime2](7) NULL,
	[exchanged_qty] [float] NULL,
	[frm_km] [varchar](10) NULL,
	[to_km] [varchar](10) NULL,
	[remarks] [varchar](200) NULL,
	[exchange_head2item_master] [int] NULL,
	[exchange_headfrm2vehicle_master] [int] NULL,
	[exchange_headfrm2branch] [int] NULL,
	[exchange_headfrm2contact] [int] NULL,
	[exchange_headto2vehicle_master] [int] NULL,
	[exchange_headto2branch] [int] NULL,
	[exchange_headto2contact] [int] NULL,
	[exchange_head2issue_details] [int] NULL,
	[exchange_head2inventory] [int] NULL,
	[assigneeType] [int] NULL,
	[assignee] [int] NULL,
	[inventoryAssigneeType] [int] NULL,
	[inventoryAssignee] [int] NULL,
	[inventorySerial_no] [int] NULL,
	[createdBy] [int] NULL,
	[updatedBy] [int] NULL,
	[createdIp] [varchar](20) NULL,
	[updatedIp] [varchar](20) NULL,
	[updatedDate] [datetime] NULL,
 CONSTRAINT [PK_tbl_exchange_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]


END

else
begin
print 'Alredy Exist TBL_EXCHANGE_HEAD'
end
GO
set quoted_identifier on

/* tbl_bill_receipts */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'entry_date'
)
begin
	alter table tbl_bill_receipts add entry_date datetime null;
	print 'new column entry_date added in table tbl_bill_receipts';
end else
	print 'new column entry_date already exists in table tbl_bill_receipts';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'isFinal'
)
begin
	alter table tbl_bill_receipts add isFinal BIT null;
	print 'new column isFinal added in table tbl_bill_receipts';
end else
	print 'new column isFinal already exists in table tbl_bill_receipts';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'OnAccount'
)
begin
	alter table tbl_bill_receipts add OnAccount BIT null;
	print 'new column OnAccount added in table tbl_bill_receipts';
end else
	print 'new column OnAccount already exists in table tbl_bill_receipts';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'OnAccountAmt'
)
begin
	alter table tbl_bill_receipts add OnAccountAmt float  null;
	print 'new column OnAccountAmt added in table tbl_bill_receipts';
end else
	print 'new column OnAccountAmt already exists in table tbl_bill_receipts';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'on_account_settled_amount'
)
begin
	alter table tbl_bill_receipts add on_account_settled_amount float  null;
	print 'new column on_account_settled_amount added in table tbl_bill_receipts';
end else
	print 'new column on_account_settled_amount already exists in table tbl_bill_receipts';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_challans_det'
	and   lower(a.name) = 'deduction_reason'
)
begin
	alter table tbl_bill_challans_det add deduction_reason Int  null;
	print 'new column deduction_reason added in table tbl_bill_challans_det';
end else
	print 'new column deduction_reason already exists in table tbl_bill_challans_det';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipt_on_account_details'
	and   lower(a.name) = 'settled_amount'
)
begin
	alter table tbl_bill_receipt_on_account_details add settled_amount float null;
	print 'new column settled_amount added in table tbl_bill_receipt_on_account_details';
end else
	print 'new column settled_amount already exists in table tbl_bill_receipt_on_account_details';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipt_on_account_details'
	and   lower(a.name) = 'on_account_id2receipt_head'
)
begin
	alter table tbl_bill_receipt_on_account_details add on_account_id2receipt_head Int null;
	print 'new column on_account_id2receipt_head added in table tbl_bill_receipt_on_account_details';
end else
	print 'new column on_account_id2receipt_head already exists in table tbl_bill_receipt_on_account_details';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'createdDate'
)
begin
	alter table tbl_bill_receipts add createdDate datetime null;
	print 'new column createdDate added in table tbl_bill_receipts';
end else
	print 'new column createdDate already exists in table tbl_bill_receipts';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'updatedDate'
)
begin
	alter table tbl_bill_receipts add updatedDate datetime null;
	print 'new column updatedDate added in table tbl_bill_receipts';
end else
	print 'new column updatedDate already exists in table tbl_bill_receipts';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'createdBy'
)
begin
	alter table tbl_bill_receipts add createdBy int null;
	print 'new column createdBy added in table tbl_bill_receipts';
end else
	print 'new column createdBy already exists in table tbl_bill_receipts';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'updatedBy'
)
begin
	alter table tbl_bill_receipts add updatedBy int null;
	print 'new column updatedBy added in table tbl_bill_receipts';
end else
	print 'new column updatedBy already exists in table tbl_bill_receipts';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'createdIp'
)
begin
	alter table tbl_bill_receipts add createdIp varchar null;
	print 'new column createdIp added in table tbl_bill_receipts';
end else
	print 'new column createdIp already exists in table tbl_bill_receipts';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'updatedIp'
)
begin
	alter table tbl_bill_receipts add updatedIp varchar null;
	print 'new column updatedIp added in table tbl_bill_receipts';
end else
	print 'new column updatedIp already exists in table tbl_bill_receipts';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'createdBranch'
)
begin
	alter table tbl_bill_receipts add createdBranch int null;
	print 'new column createdBranch added in table tbl_bill_receipts';
end else
	print 'new column createdBranch already exists in table tbl_bill_receipts';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'updatedBranch'
)
begin
	alter table tbl_bill_receipts add updatedBranch int null;
	print 'new column updatedBranch added in table tbl_bill_receipts';
end else
	print 'new column updatedBranch already exists in table tbl_bill_receipts';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'doc_approval_status2app_elm'
)
begin
	alter table tbl_bill_receipts add doc_approval_status2app_elm int null;
	print 'new column doc_approval_status2app_elm added in table tbl_bill_receipts';
end else
	print 'new column doc_approval_status2app_elm already exists in table tbl_bill_receipts';

go
--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'IFSC_code'
)
begin
	alter table tbl_bill_receipts add IFSC_code varchar(30) null;
	print 'new column IFSC_code added in table tbl_bill_receipts';
end else
	print 'new column IFSC_code already exists in table tbl_bill_receipts';

go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'adv_type2app_list'
)
begin
	alter table tbl_bill_receipts add adv_type2app_list int null;
	print 'new column adv_type2app_list added in table tbl_bill_receipts';
end else
	print 'new column adv_type2app_list already exists in table tbl_bill_receipts';

go

--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'Trans_type2app_list'
)
begin
	alter table tbl_vmaster add Trans_type2app_list int null;
	print 'new column Trans_type2app_list added in table tbl_vmaster';
end else
	print 'new column Trans_type2app_list already exists in table tbl_vmaster';

go

--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'Approval_dt'
)
begin
	alter table tbl_vmaster add Approval_dt datetime null;
	print 'new column Approval_dt added in table tbl_vmaster';
end else
	print 'new column Approval_dt already exists in table tbl_vmaster';

go
--Vmaster_Approval2app_elm
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'Vmaster_Approval2app_elm'
)
begin
	alter table tbl_vmaster add Vmaster_Approval2app_elm int null;
	print 'new column Vmaster_Approval2app_elm added in table tbl_vmaster';
end else
	print 'new column Vmaster_Approval2app_elm already exists in table tbl_vmaster';

go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'vmaster_Approval2user'
)
begin
	alter table tbl_vmaster add vmaster_Approval2user int null;
	print 'new column vmaster_Approval2user added in table tbl_vmaster';
end else
	print 'new column vmaster_Approval2user already exists in table tbl_vmaster';

go
--Trans_type2app_list
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vmaster'
	and   lower(a.name) = 'Trans_type2app_list'
)
begin
	alter table tbl_vmaster add Trans_type2app_list int null;
	print 'new column Trans_type2app_list added in table tbl_vmaster';
end else
	print 'new column Trans_type2app_list already exists in table tbl_vmaster';

go

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'currency2cur', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'exhrate', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'attachment_id', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'net_pay', @DataType   = 'float', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_cntr_charge_scope_details', @ColumnName = 'applychrge_unit2app_elm', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_challen_head', @ColumnName = '_f_row_id', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_challen_head', @ColumnName = '_f_obj_id', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'pay_type2app_elm', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'deduction', @DataType   = 'FLOAT', @IsNullable = 1;EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'deduction', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BUS_ACC', @ColumnName = 'InvoiceNumberSchema', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'transport_vendor2bus_cust', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_chrg_tmpl_det', @ColumnName = 'applychrge_unit2app_elm', @DataType   = 'INT', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'ConsolidateEwayBills', @DataType   = 'VARCHAR(500)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'temofrom2area', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'temofrom2area', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'tempoto2area', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'tempo2godown', @DataType   = 'INT', @IsNullable = 1;


-- Area Columns
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','lhs_from_area2area','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','lhs_to_area2area','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','to_area_city_distance','FLOAT',1;

-- Billing & Party
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','billing_party2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','pay_type2app_list_elm','INT',1;

-- Names
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','consignor_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','consignee_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','vendor_contact_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','vendor_contact_phone','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','customer_contact_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','customer_contact_phone','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','supervisor_name','VARCHAR(200)',1;

-- Invoice
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','item_description','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','invoice_no','VARCHAR(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','invoice_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','invoice_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','reference_no','VARCHAR(200)',1;

-- Quantity / Payment
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','meter_reading','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','advance_paid','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_head','advance_received','FLOAT',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_grn_head','state2state','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_grn_head','supplier_contact2partyContact','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_grn_head','total_discount','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_grn_head','state2state','INT',1;
set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'item_nature2app_elm'
)
begin
	alter table TBL_GRN_HEAD add item_nature2app_elm int null;
	print 'new column item_nature2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column item_nature2app_elm already exists in table TBL_GRN_HEAD';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'gst_type2app_elm'
)
begin
	alter table TBL_GRN_HEAD add gst_type2app_elm int null;
	print 'new column gst_type2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column gst_type2app_elm already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'total_tcs'
)
begin
	alter table TBL_GRN_HEAD add total_tcs float null;
	print 'new column total_tcs added in table TBL_GRN_HEAD';
end else
	print 'new column total_tcs already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'Tbl_GRN_DETAIL'
	and   lower(a.name) = 'row_id2po_details'
)
begin
	alter table Tbl_GRN_DETAIL add row_id2po_details int null;
	print 'new column row_id2po_details added in table Tbl_GRN_DETAIL';
end else
	print 'new column row_id2po_details already exists in table Tbl_GRN_DETAIL';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grndet', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grnhead', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'currency2cur ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'payment_mode2app_elm ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_dt', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'trans_no', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_bank2ledgers', @DataType   = 'int', @IsNullable = 1;

set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'item_nature2app_elm'
)
begin
	alter table TBL_GRN_HEAD add item_nature2app_elm int null;
	print 'new column item_nature2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column item_nature2app_elm already exists in table TBL_GRN_HEAD';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'gst_type2app_elm'
)
begin
	alter table TBL_GRN_HEAD add gst_type2app_elm int null;
	print 'new column gst_type2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column gst_type2app_elm already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'total_tcs'
)
begin
	alter table TBL_GRN_HEAD add total_tcs float null;
	print 'new column total_tcs added in table TBL_GRN_HEAD';
end else
	print 'new column total_tcs already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'Tbl_GRN_DETAIL'
	and   lower(a.name) = 'row_id2po_details'
)
begin
	alter table Tbl_GRN_DETAIL add row_id2po_details int null;
	print 'new column row_id2po_details added in table Tbl_GRN_DETAIL';
end else
	print 'new column row_id2po_details already exists in table Tbl_GRN_DETAIL';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grndet', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grnhead', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'currency2cur ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'payment_mode2app_elm ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_dt', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'trans_no', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_bank2ledgers', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','grn_no','VARCHAR(100)',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_cgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_sgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_igst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_ugst','FLOAT',1;

-- Grand & TDS
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','grand_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_tds','FLOAT',1;


EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','amount','FLOAT',1;

EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','cost_center2cost_centres','INT',1;

EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','perSGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','perIGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','perCGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','perUGST','FLOAT',1;

-- HSN & Taxable
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','hsn','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','taxable_Amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','net_Amount','FLOAT',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_BILL_SUBMISSION','upload_dir','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_BILL_SUBMISSION','bill_sub_status2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_BILL_SUBMISSION','bill_sub_status2app_elm','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_gdm_head','cons_eway_bill_no','varchar(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_gdm_head','driver_name','varchar(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_gdm_head','veh_cell_no','varchar(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust','gst_cust_wise','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust','bill_report_path','varchar(max)',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDRESS','address2city','int',1;
 --tbl_additional_charge_head 
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDRESS','additionalcharge_status2app_elm','int',1;



EXEC lgt_sp_AddColumnIfNotExists 'tbl_toll_tax_detail','Doc_Type2app_list','INT',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_toll_tax_detail','Doc_Id','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_challen_head_sales','bill_fwd_status2app_list','INT',1;


EXEC lgt_sp_AddColumnIfNotExists 'tbl_item_master','brand_name','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_item_master','model_no','varchar(500)',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','additionalcharge_status2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','charge_amount','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_CHALLEN_CHARGES_SALES','is_aux','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LOADINGSHEET_HEAD','ls_frmbr2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_details_purchase','minimum_weight','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_head_franchise','isselfcontract','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_contract_details_franchise','minimum_weight','float',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','NavManuHead','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_COMPONENT_MASTER','IsActive','INT',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_city','city2region','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_AREA','category','varchar(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDRESS','address2region','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ADDRESS','party2bus_cust','INT',1;


EXEC lgt_sp_AddColumnIfNotExists '[TBL_REFERENCE ]','Ref_FromDocument','varchar(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ITEM_PURCHASE','ITEM_NATURE','varchar(max)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','serial_no','varchar(max)',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','km','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','amount','float',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','issue_det2issue_vehiclemaster','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','issue_det2issue_contact','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','issue_det2issue_branch','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','issue_det2stock_detail','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_ITEM_MASTER','item2hsn_head','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_lhs_det','row_id2lr_head','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','consignor_gst_no','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','consignee_gst_no','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','createdDate','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','cheque_dt','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','PolicyValidupToDate','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','billing_party_gst_no','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','parking_id','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','cargo_ready_date','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','expected_collection_date','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','route','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','revised_schedule_date','datetime2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','is_autolr','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','job_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','hawb_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','be_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','eway_bill_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_head','eway_bill_validupto','datetime',1;


EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_details','job_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_details','hawb_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_details','be_no','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_details','eway_bill_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_lr_details','eway_bill_validupto','datetime',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_BRANCH','is_online_print','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_CATEGORY_MASTER','isbranch','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CATEGORY_MASTER','isperson','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CATEGORY_MASTER','isvehicle','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CITY','city2country','int',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_ISSUE_DETAIL','serialNo','varchar(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_HEAD','ConsolidateEwayBills','varchar(500)',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_BRANCH','branches2ledgersBank','int',1; 



exec rwf_sp_create_seq_for_table @sTableName='TBL_LAR_HEAD', @sSeqName='seq_LAR_HEAD';

exec rwf_sp_create_seq_for_table @sTableName='TBL_LAR_DETAILS', @sSeqName='seq_LAR_DETAILS';

exec rwf_sp_create_seq_for_table @sTableName='TBL_LAR_EXTRA_DETAILS', @sSeqName='seq_LAR_EXTRA_DETAILS';


IF OBJECT_ID('dbo.TBL_LHS_ADDITIONAL_EXP', 'U') IS NULL
BEGIN
CREATE TABLE [dbo].[TBL_LHS_ADDITIONAL_EXP](
	[row_id] [int] NOT NULL,
	[lhs_addexp2lhs_head] [int] NULL,
	linked_dt datetime2 NULL,
	[perticulars] [varchar](max) NULL,
	[remark] [varchar](max) NULL,
	[currency2currency] [int] NULL,
	[amount] [float] NULL,

 CONSTRAINT [PK_tbl_lhs_additional_exp] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
print 'Table TBL_LHS_ADDITIONAL_EXP Added '

end 
else
begin
print 'Table TBL_LHS_ADDITIONAL_EXP Alredy Exist'
end
GO
exec rwf_sp_create_seq_for_table @sTableName='tbl_lhs_additional_exp', @sSeqName='seq_lhs_additional_exp';

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='consignor_gst_no',@DataType='varchar(50)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='consignee_gst_no',@DataType='varchar(50)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='createdDate',@DataType='datetime',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='ConsigneeMobileNo',@DataType='varchar(20)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='EwayBill_Response',@DataType='varchar(4000)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='IsFreightUpToBranch',@DataType='bit',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='IsLTTL',@DataType='bit',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='IsPrintWtoutChrg',@DataType='bit',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='ReturnGCRowId',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='local_tempo_no',@DataType='nvarchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='TempoCellNo',@DataType='nvarchar(100)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='PolicyNo',@DataType='nvarchar(600)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='TransactionID',@DataType='nvarchar(400)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='TDSPercentage',@DataType='float(8)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='OtherChargeDesc',@DataType='nvarchar(600)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='PolicyValidupToDate',@DataType='datetime',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='ConsignorMobileNo',@DataType='varchar(20)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='lr_freightupto2branch',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='GSTNoStatus2app_elm',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='OPS_STATUS',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='cargo_ready_date',@DataType='datetime',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='route',@DataType='varchar(100)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='revised_schedule_date',@DataType='datetime',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='is_autolr',@DataType='bit',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lr_head',@ColumnName='is_used_after_closed',@DataType='int',@IsNullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_CHALLEN_CHARGES_SALES',@ColumnName='is_allow',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LHS_ADDITIONAL_EXP', @ColumnName = 'exp2chrghead', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'is_payment', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'is_payment', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipt_on_account_details', @ColumnName = 'is_payment', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_RECEIPTS', @ColumnName = 'not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'attachment_id', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'net_pay', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_Payment_receipts', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_Payment_receipts', @ColumnName = 'attachment_id', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_Payment_receipts', @ColumnName = 'not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_Payment_receipts', @ColumnName = 'net_pay', @DataType   = 'float', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'is_payment', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipt_on_account_details', @ColumnName = 'is_payment', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = '[TBL_REFERENCE ]', @ColumnName = 'Ref_FromDocument', @DataType   = 'varchar(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_REFERENCE ', @ColumnName = 'is_not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_FORWARDED_HEAD ', @ColumnName = 'created_branch', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head ', @ColumnName = 'pod_sub_status2app_list_elm', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BUS_CUST ', @ColumnName = 'tds2tds_mastr', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head ', @ColumnName = 'trailer_number', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'transporter2bus_cust', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'row_id2rfq_entry', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'TotalPlanned_CBM', @DataType   = 'double', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LR_HEAD', @ColumnName = 'pod_fwd_status2app_list_elm', @DataType   = 'INT', @IsNullable = 1;
 EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='pod_current_branch',@DataType='INT',@IsNullable=1;



--is_payment tbl_bill_receipt_on_account_details
































