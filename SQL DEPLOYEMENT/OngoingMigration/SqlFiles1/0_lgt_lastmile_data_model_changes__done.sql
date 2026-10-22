/* 
	Date			: 15-05-2024
	Description	: All changes to LastMile data model as needed for migration from ASPX to new architecture
	
*/
set quoted_identifier on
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
	and   lower(a.name) = 'lr_payment_mode2app_elm'
)
begin
	alter table tbl_lr_head
	add lr_payment_mode2app_elm int null;
	print 'new column `lr_payment_mode2app_elm` added in table tbl_lr_head';
end else
	print 'new column `lr_payment_mode2app_elm` already exists in table tbl_lr_head';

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


if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'tbl_vm_rowid'	
) begin
CREATE TABLE [dbo].[tbl_vm_rowid](
	[tbl_id] [int] NOT NULL,
	[offset] [int] NOT NULL,
 CONSTRAINT [PK_tbl_vm_rowid] PRIMARY KEY CLUSTERED 
(
	[tbl_id] ASC,
	[offset] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
end
GO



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
