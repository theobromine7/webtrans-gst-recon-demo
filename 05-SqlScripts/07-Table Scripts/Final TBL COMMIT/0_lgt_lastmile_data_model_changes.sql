
/* 
	Date			: 15-05-2024
	Description	: All changes to LastMile data model as needed for migration from ASPX to new architecture
	
*/
set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LR_HEAD'
	and   lower(a.name) = 'OPS_STATUS'
)
begin
	alter table TBL_LR_HEAD
	add OPS_STATUS int null;
	print 'new column `OPS_STATUS` added in table TBL_LR_HEAD';
end else
	print 'new column `OPS_STATUS` already exists in table TBL_LR_HEAD';
go


--if not exists (select row_id from tbl_ledgers where sub_name like 'ADHOCK')
--	begin 
--	declare @maxled  as int  =(select max(row_id ) +1 from tbl_ledgers)
--	insert into tbl_ledgers values (@maxled ,
--			'ADHOCK',0,0,268435436,'DIRECT INCOME','',268435547,null,268435457,0,0,null) 
--	 update TBL_APP_CONFIG_VAR set def_value = @maxled where var_name ='ADHOCK'
--	end
--	else 
--	begin
--		declare @existsled  as int  =(select row_id from tbl_ledgers where sub_name like 'ADHOCK')
--		 update TBL_APP_CONFIG_VAR set def_value = @existsled where var_name ='ADHOCK'
--	end

/* new field (1) in TBL_VMASTER  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_BILL_CHALLANS_DET'
	and   lower(a.name) = '_f_row_id'
)
begin
	alter table TBL_BILL_CHALLANS_DET
	add _f_row_id int null;
	print 'new column `_f_row_id` added in table TBL_BILL_CHALLANS_DET';
end else
	print 'new column `_f_row_id` already exists in table TBL_BILL_CHALLANS_DET';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_BILL_CHALLANS_DET'
	and   lower(a.name) = 'f_obj_id'
)
begin
	alter table TBL_BILL_CHALLANS_DET
	add f_obj_id int null;
	print 'new column `f_obj_id` added in table TBL_BILL_CHALLANS_DET';
end else
	print 'new column `f_obj_id` already exists in table TBL_BILL_CHALLANS_DET';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_VMASTER'
	and   lower(a.name) = 'APIEntry'
)
begin
	alter table TBL_VMASTER
	add APIEntry int null;
	print 'new column `APIEntry` added in table TBL_VMASTER';
end else
	print 'new column `APIEntry` already exists in table TBL_VMASTER';

go

/* new field (1) in tbl_lr_head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'PaidPaymentStatus2App_Elm'
)
begin
	alter table tbl_lr_head
	add PaidPaymentStatus2App_Elm int null;
	print 'new column `PaidPaymentStatus2App_Elm` added in table tbl_lr_head';
end else
	print 'new column `PaidPaymentStatus2App_Elm` already exists in table tbl_lr_head';

go

/* new field (1) in tbl_lr_head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'ToPayPaymentStatus2App_Elm'
)
begin
	alter table tbl_lr_head
	add ToPayPaymentStatus2App_Elm int null;
	print 'new column `ToPayPaymentStatus2App_Elm` added in table tbl_lr_head';
end else
	print 'new column `ToPayPaymentStatus2App_Elm` already exists in table tbl_lr_head';

go

--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_CHALLEN_DETAILS_SALES'
	and   lower(a.name) = '_f_obj_id'
)
begin
	alter table TBL_CHALLEN_DETAILS_SALES
	add _f_obj_id int null;
	print 'new column `_f_obj_id` added in table TBL_CHALLEN_DETAILS_SALES';
end else
	print 'new column `_f_obj_id` already exists in table TBL_CHALLEN_DETAILS_SALES';

go
--

/* TBL_CHALLEN_HEAD_SALES */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'TBL_CHALLEN_HEAD_SALES'	
) begin
	CREATE TABLE [dbo].[TBL_CHALLEN_HEAD_SALES](
	[row_id] [int] NOT NULL,
	[challen_id] [varchar](50) NULL,
	[create_dt] [datetime2](7) NULL,
	[total_amount] [float] NULL,
	[CGST] [float] NULL,
	[SGST] [float] NULL,
	[IGST] [float] NULL,
	[UGST] [float] NULL,
	[TDS] [float] NULL,
	[Deduction] [float] NULL,
	[chal_note] [varchar](max) NULL,
	[chal_status] [int] NULL,
	[reserv1] [varchar](50) NULL,
	[reserv2] [varchar](50) NULL,
	[reserv3] [int] NULL,
	[reserv4] [float] NULL,
	[chal_createdby2branch] [int] NULL,
	[chal_createdfor2bus_acc] [int] NULL,
	[chal_createdfor2bus_dept] [int] NULL,
	[chal_createdby2user] [int] NULL,
	[chal_type2app_elm] [int] NULL,
	[chal_for2bus_cust] [int] NULL,
	[chal_doc_type2app_elm] [int] NULL,
	[chal_sale_sub_type] [varchar](50) NULL,
	[old_inv_date] [datetime2](7) NULL,
	[old_inv_num] [varchar](25) NULL,
	[inv_state2app_elm] [int] NULL,
	[inv_status2app_elm] [int] NULL,
	[inv_tot_amt] [float] NULL,
	[vehicle_no] [varchar](20) NULL,
	[veh_ven_wise] [int] NULL,
	[inv_vehicle2vehicle] [int] NULL,
	[inv_veh_own_type2app_elm] [int] NULL,
	[inv_type2app_elm] [int] NULL,
	[paid_frm_date] [datetime2](7) NULL,
	[paid_to_date] [datetime2](7) NULL,
	[vendor_bill_no] [varchar](100) NULL,
	[chal_own_inv2bus_cust] [int] NULL,
	[vendor_bill_date] [datetime2](7) NULL,
	[is_edit] [int] NULL,
	[chal_bp2app_elm] [int] NULL,
	[sertaxamt] [float] NULL,
	[sertax_pay2app_elm] [int] NULL,
	[third_party2bus_cust] [int] NULL,
	[challen_head2mathadihead] [int] NULL,
	[updatedate] [datetime2](7) NULL,
	[challen_god2godown] [int] NULL,
	[pos_id] [varchar](150) NULL,
	[trans_no] [varchar](150) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[bill_of_entry] [varchar](50) NULL,
	[hsnsac_no] [varchar](20) NULL,
	[rec_person2contact] [int] NULL,
	[upload_path] [nvarchar](max) NULL,
	[IsMailSent] [int] NULL,
	[mail_ids] [nvarchar](max) NULL,
	[receiptmode2AppElm] [int] NULL,
	[transaction_id] [varchar](50) NULL,
	[transaction_date] [date] NULL,
	[bank2Ledger] [int] NULL,
	[Total_Received_Amount] [float] NULL,
	[isFinal] [int] NULL,
 CONSTRAINT [PK_tbl_challen_head_sales] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
	print 'new table `TBL_CHALLEN_HEAD_SALES` created';
end else
	print 'new table `TBL_CHALLEN_HEAD_SALES` already exists';
		
go

/* TBL_CHALLEN_DETAILS_SALES */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'TBL_CHALLEN_DETAILS_SALES'	
) begin
	CREATE TABLE [dbo].[TBL_CHALLEN_DETAILS_SALES](
	[row_id] [int] NOT NULL,
	[chal_for2chal_head] [int] NULL,
	[chal_for2challr_head] [int] NULL,
	[TDS] [float] NULL,
	[Deduction] [float] NULL,
	[BookingAmount] [float] NULL,
	[AdditionalCharges] [float] NULL,
	[CSAmount] [float] NULL,
	[RecievedAmount] [float] NULL,
	[Receiver] [varchar](250) NULL,
	[createdate] [datetime] NULL,
	[updatedate] [datetime] NULL,
	[CGST] [float] NULL,
	[SGST] [float] NULL,
	[IGST] [float] NULL,
	[last_lr_ops_status2app_elm] [int] NULL,
 CONSTRAINT [PK_TBL_CHALLEN_DETAILS_SALES_1] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
	print 'new table `TBL_CHALLEN_DETAILS_SALES` created';
end else
	print 'new table `TBL_CHALLEN_DETAILS_SALES` already exists';
		
go

/* TBL_CHALLEN_CHARGES_SALES */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'TBL_CHALLEN_CHARGES_SALES'	
) begin

CREATE TABLE [dbo].[TBL_CHALLEN_CHARGES_SALES](
	[row_id] [int] NOT NULL,
	[charges_amount] [float] NULL,
	[reserv2] [varchar](max) NULL,
	[reserv3] [varchar](100) NULL,
	[reserv4] [int] NULL,
	[chal_charges2charg_head] [int] NULL,
	[chal_for2chal_head] [int] NULL,
	[reserv5] [float] NULL,
	[reserv6] [float] NULL,
	[chal_chrg_bp2app_elm] [int] NULL,
	[chal_for2challr_head] [int] NULL,
	[createdate] [datetime2](7) NULL,
	[updatedate] [datetime2](7) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
 CONSTRAINT [PK_tbl_challen_details_sales] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
	print 'new table `TBL_CHALLEN_CHARGES_SALES` created';
end else
	print 'new table `TBL_CHALLEN_CHARGES_SALES` already exists';
		
go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_HEAD '
	and   lower(a.name) = 'vendor2bus_Cust'
)
begin
	alter table TBL_TEMPOSHEET_HEAD 
	add vendor2bus_Cust int null;
	print 'new column `vendor2bus_Cust` added in table TBL_TEMPOSHEET_HEAD ';
end else
	print 'new column `vendor2bus_Cust` already exists in table TBL_TEMPOSHEET_HEAD ';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_Det '
	and   lower(a.name) = 'LR_OPS_STATUS2APP_ELM'
)
begin
	alter table TBL_TEMPOSHEET_Det 
	add LR_OPS_STATUS2APP_ELM int null;
	print 'new column `LR_OPS_STATUS2APP_ELM` added in table TBL_TEMPOSHEET_Det';
end else
	print 'new column `LR_OPS_STATUS2APP_ELM` already exists in table TBL_TEMPOSHEET_Det ';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_Det '
	and   lower(a.name) = 'ret_reason2reason_Master'
)
begin
	alter table TBL_TEMPOSHEET_Det 
	add LR_OPS_STATUS2APP_ELM int null;
	print 'new column `ret_reason2reason_Master` added in table TBL_TEMPOSHEET_Det';
end else
	print 'new column `ret_reason2reason_Master` already exists in table TBL_TEMPOSHEET_Det';

go

/* TBL_Settlement_Head */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'TBL_Settlement_Head'	
) begin

CREATE TABLE [dbo].[TBL_Settlement_Head](
	[row_id] [int] NOT NULL,
	[settlement_no] [varchar](50) NULL,
	[create_dt] [datetime2](7) NULL,
	[financialyer2finyear] [int] NULL,
	[entry_date] [datetime2](7) NULL,
	[settlement_by] [int] NULL,
	[set_createdby2branch] [int] NULL,
	[set_createdfor2bus_acc] [int] NULL,
	[set_createdfor2bus_dept] [int] NULL,
	[set_createdby2user] [int] NULL,
	[remark] [varchar](150) NULL,
	[_f_row_id] [int] NULL,
	[_f_obj_id] [int] NULL,
	[isFinal] [int] NULL,
	[payment_status2app_elm] [int] NULL,
	[bank2Ledger] [int] NULL,
	[transaction_id] [varchar](50) NULL,
	[transaction_date] [date] NULL,
	[set_for2bus_cust] [int] NULL,
 CONSTRAINT [PK_tbl_settlement_head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[settlement_no] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]

	print 'new table `TBL_Settlement_Head` created';
end else
	print 'new table `TBL_Settlement_Head` already exists';
		
go

/* TBL_settlement_detail */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'TBL_settlement_detail'	
) begin

CREATE TABLE [dbo].[TBL_settlement_detail](
	[row_id] [int] NOT NULL,
	[set_for2st_head] [int] NOT NULL,
	[challen2challen_head] [int] NULL,
	[lr2lr_head] [int] NULL,
	[ops_status2app_elm] [int] NULL,
	[payment_status2app_elm] [int] NULL,
	[transaction_id] [varchar](50) NULL,
	[transaction_date] [date] NULL,
	[bank2Ledger] [int] NULL,
	[Total_Received_Amount] [float] NULL,
	[createdate] [datetime] NULL,
	[TDS] [float] NULL,
	[Deduction] [float] NULL,
	[DeductionReason] [varchar](max) NULL,
	[CGST] [float] NULL,
	[SGST] [float] NULL,
	[IGST] [float] NULL,
	[CSAMOUNT] [float] NULL,
	[set_for2ts_head] [int] NULL,
 CONSTRAINT [PK_TBL_settlement_detail] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	print 'new table `TBL_settlement_detail` created';
end else
	print 'new table `TBL_settlement_detail` already exists';
		
go

--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_CHALLEN_HEAD_SALES'
	and   lower(a.name) = 'assigne2contact'
)
begin
	alter table TBL_CHALLEN_HEAD_SALES
	add assigne2contact int null;
	print 'new column `assigne2contact` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `assigne2contact` already exists in table TBL_CHALLEN_HEAD_SALES';
go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_CHALLEN_HEAD_SALES'
	and   lower(a.name) = 'webimg'
)
begin
	alter table TBL_CHALLEN_HEAD_SALES
	add webimg nvarchar(MAX) null;
	print 'new column `webimg` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `webimg` already exists in table TBL_CHALLEN_HEAD_SALES';
go



--
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_CHALLEN_DETAILS_SALES'
	and   lower(a.name) = 'phn_no'
)
begin
	alter table TBL_CHALLEN_DETAILS_SALES
	add phn_no nvarchar(15) null;
	print 'new column `phn_no` added in table TBL_CHALLEN_DETAILS_SALES';
end else
	print 'new column `phn_no` already exists in table TBL_CHALLEN_DETAILS_SALES';
go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_settlement_detail'
	and   lower(a.name) = 'additionalcharge'
)
begin
	alter table tbl_settlement_detail
	add additionalcharge float null;
	print 'new column `additionalcharge` added in table tbl_settlement_detail';
end else
	print 'new column `additionalcharge` already exists in table tbl_settlement_detail';
go


--approvestatus2applist
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_CHALLEN_HEAD_SALES'
	and   lower(a.name) = 'approvestatus2applist'
)
begin
	alter table TBL_CHALLEN_HEAD_SALES
	add approvestatus2applist int null;
	print 'new column `approvestatus2applist` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `approvestatus2applist` already exists in table TBL_CHALLEN_HEAD_SALES';
go

--insert cs approve in tbl app list
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'CS_APPROVE_STATUS')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'CS_APPROVE_STATUS', 'CS_APPROVE_STATUS', NULL, NULL
    FROM tbl_app_list;
END

-- Insert Approve
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'APPROVE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'APPROVE', 1, 'APPROVE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'CS_APPROVE_STATUS'),
           '', NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

--
-- Insert INITIATE
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'INITIATE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'INITIATE', 1, 'INITIATE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'CS_APPROVE_STATUS'),
           '', NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

--
-- Insert REJECT
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'REJECT')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'REJECT', 1, 'REJECT', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'CS_APPROVE_STATUS'),
           '', NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_HEAD '
	and   lower(a.name) = 'tempo2godown'
)
begin
	alter table TBL_TEMPOSHEET_HEAD 
	add tempo2godown int null;
	print 'new column `tempo2godown` added in table TBL_TEMPOSHEET_HEAD ';
end else
	print 'new column `tempo2godown` already exists in table TBL_TEMPOSHEET_HEAD ';

go

--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_settlement_head '
	and   lower(a.name) = 'set2godown'
)
begin
	alter table tbl_settlement_head 
	add set2godown int null;
	print 'new column `set2godown` added in table tbl_settlement_head ';
end else
	print 'new column `set2godown` already exists in table tbl_settlement_head ';

go
--godown,dept
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_HEAD '
	and   lower(a.name) = 'temp2dept'
)
begin
	alter table TBL_TEMPOSHEET_HEAD 
	add temp2dept int null;
	print 'new column `temp2dept` added in table TBL_TEMPOSHEET_HEAD ';
end else
	print 'new column `temp2dept` already exists in table TBL_TEMPOSHEET_HEAD ';

go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TEMPOSHEET_HEAD '
	and   lower(a.name) = 'tempo2buisness_acc'
)
begin
	alter table TBL_TEMPOSHEET_HEAD 
	add tempo2buisness_acc int null;
	print 'new column `tempo2buisness_acc` added in table TBL_TEMPOSHEET_HEAD ';
end else
	print 'new column `tempo2buisness_acc` already exists in table TBL_TEMPOSHEET_HEAD ';

go
--remaark
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_settlement_detail '
	and   lower(a.name) = 'remark'
)
begin
	alter table tbl_settlement_detail 
	add remark varchar(max) null;
	print 'new column `remark` added in table tbl_settlement_detail ';
end else
	print 'new column `remark` already exists in table tbl_settlement_detail ';

go
IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE object_id = OBJECT_ID('tbl_vehicle_master') AND name = 'speed'
)
BEGIN
    ALTER TABLE tbl_vehicle_master ADD speed VARCHAR(30) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE object_id = OBJECT_ID('tbl_vehicle_master') AND name = 'current_status'
)
BEGIN
    ALTER TABLE tbl_vehicle_master ADD current_status VARCHAR(50) NULL;
END
GO

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'Total_Received_Amount', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CHALLEN_HEAD_SALES', @ColumnName = 'Total_Received_Amount', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CHALLEN_HEAD_SALES', @ColumnName = 'attachment_id', @DataType   = 'varchar(max)', @IsNullable = 1;


--setlemnt details column 
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'rec_user2user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'is_final', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'rec_date', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'rec_branch2branch', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'is_rec', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_head', @ColumnName = 'final_user2user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_head', @ColumnName = 'final_approve_date', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'is_return_from_ds', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'link2temposheet', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'is_posting_dn', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_head', @ColumnName = 'assignee_person2user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_head', @ColumnName = 'rto2vehmaster', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_head', @ColumnName = 'supervisor2buscust', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bus_cust', @ColumnName = 'route_name', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bus_cust', @ColumnName = 'txp_type', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'total_pending_amount', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CHALLEN_DETAILS_SALES', @ColumnName = 'is_partial', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CHALLEN_DETAILS_SALES', @ColumnName = 'is_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_CHARGES_SALES',@ColumnName='chal_for2challr_charges',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='bill_currunt_branch',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_settlement_detail', @ColumnName = 'is_cancel', @DataType   = 'int', @IsNullable = 1;
--
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'route', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'route', @DataType   = 'varchar(max)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='party2adress',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='remark',@DataType='varchar(max)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 's_legacy_session_data', @ColumnName = 'legacy_session_data', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='invoicetype2applist',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='part2state',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHALLEN_HEAD_SALES',@ColumnName='partygstno',@DataType='varchar(200)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_vehicle_master',@ColumnName='veh2ledger',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_employee_master',@ColumnName='emp2ledger',@DataType='int',@IsNullable=1;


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






--
