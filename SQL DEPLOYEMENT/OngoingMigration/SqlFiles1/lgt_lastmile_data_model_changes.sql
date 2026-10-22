/* 
	Date			: 31-05-2024
	Description	: All changes to LastMile data model as needed for migration from ASPX to new architecture
	
*/


/* TBL_settlement_detail */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = lower('TBL_settlement_detail')	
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


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_settlement_detail')
	and   lower(a.name) = lower('settlement_by')
)
begin
	alter table TBL_settlement_detail 
	add settlement_by int null;
	print 'new column `settlement_by` added in table TBL_settlement_detail';
end else
	print 'new column `settlement_by` already exists in table TBL_settlement_detail';

CREATE UNIQUE INDEX uidx_settlement_detail ON tbl_Settlement_Detail  (challen2challen_head, lr2lr_head, ops_status2app_elm, payment_status2app_elm, settlement_by)
go

set quoted_identifier on

/* new field (1) in TBL_settlement_detail  */
	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_settlement_detail')
	and   lower(a.name) = lower('ReturnReason')
)
begin
	alter table TBL_settlement_detail 
	add  ReturnReason [varchar](8000)
	print 'new column `ReturnReason` added in table TBL_settlement_detail';
end else
	print 'new column `ReturnReason` already exists in table TBL_settlement_detail';


/* new field (1) in tbl_lr_head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lr_head')
	and   lower(a.name) = lower('PaidPaymentStatus2App_Elm')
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
	and   lower(b.name) = lower('tbl_lr_head')
	and   lower(a.name) = lower('ToPayPaymentStatus2App_Elm')
)
begin
	alter table tbl_lr_head
	add ToPayPaymentStatus2App_Elm int null;
	print 'new column `ToPayPaymentStatus2App_Elm` added in table tbl_lr_head';
end else
	print 'new column `ToPayPaymentStatus2App_Elm` already exists in table tbl_lr_head';

go

/* TBL_CHALLEN_HEAD_SALES */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = lower('TBL_CHALLEN_HEAD_SALES')	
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
	select 1	from sys.objects where type = 'U' and lower(name) = lower('TBL_CHALLEN_DETAILS_SALES')	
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
	select 1	from sys.objects where type = 'U' and lower(name) = lower('TBL_CHALLEN_CHARGES_SALES')	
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
	and   lower(b.name) = lower('TBL_TEMPOSHEET_HEAD')
	and   lower(a.name) = lower('vendor2bus_Cust')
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
	and   lower(b.name) = lower('TBL_TEMPOSHEET_Det')
	and   lower(a.name) = lower('LR_OPS_STATUS2APP_ELM')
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
	and   lower(b.name) = lower('TBL_TEMPOSHEET_Det')
	and   lower(a.name) = lower('ret_reason2reason_Master')
)
begin
	alter table TBL_TEMPOSHEET_Det 
	add ret_reason2reason_Master int null;
	print 'new column `ret_reason2reason_Master` added in table TBL_TEMPOSHEET_Det';
end else
	print 'new column `ret_reason2reason_Master` already exists in table TBL_TEMPOSHEET_Det';

go

/* TBL_Settlement_Head */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = lower('TBL_Settlement_Head')	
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

/* new field (1) in tbl_lr_head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lr_head')
	and   lower(a.name) = lower('PaidPaymentStatus2App_Elm')
)
begin
	alter table tbl_lr_head
	add PaidPaymentStatus2App_Elm int null;
	print 'new column `PaidPaymentStatus2App_Elm` added in table tbl_lr_head';
end else
	print 'new column `PaidPaymentStatus2App_Elm` already exists in table tbl_lr_head';

go

/* new field (1) in TBL_BILL_CHALLANS_DET  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_CHALLANS_DET')
	and   lower(a.name) = lower('_f_row_id')
)
begin
	alter table TBL_BILL_CHALLANS_DET
	add _f_row_id int null;
	print 'new column `_f_row_id` added in table TBL_BILL_CHALLANS_DET';
end else
	print 'new column `_f_row_id` already exists in table TBL_BILL_CHALLANS_DET';

go

/* new field (1) in TBL_BILL_CHALLANS_DET  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_CHALLANS_DET')
	and   lower(a.name) = lower('_f_obj_id')
)
begin
	alter table TBL_BILL_CHALLANS_DET
	add _f_obj_id int null;
	print 'new column `_f_obj_id` added in table TBL_BILL_CHALLANS_DET';
end else
	print 'new column `_f_obj_id` already exists in table TBL_BILL_CHALLANS_DET';

go

/* new field (1) in TBL_Settlement_Head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_Settlement_Head')
	and   lower(a.name) = lower('set_for2ts_head')
)
begin
	alter table TBL_Settlement_Head 
	add  set_for2ts_head int
	print 'new column `set_for2ts_head` added in table TBL_Settlement_Head';
end else
	print 'new column `set_for2ts_head` already exists in table TBL_Settlement_Head';

go

/* new field (1) in TBL_Settlement_Head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_Settlement_Head')
	and   lower(a.name) = lower('SaveThrAngularPage')
)
begin
	alter table TBL_Settlement_Head 
	add  SaveThrAngularPage int default 0
	print 'new column `SaveThrAngularPage` added in table TBL_Settlement_Head';
end else
	print 'new column `SaveThrAngularPage` already exists in table TBL_Settlement_Head';

go


/* new field (1) in TBL_Settlement_Head  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_temposheet_head')
	and   lower(a.name) = lower('SaveThrAngularPage')
)
begin
	alter table TBL_temposheet_head 
	add  SaveThrAngularPage int default 0
	print 'new column `SaveThrAngularPage` added in table TBL_temposheet_head';
end else
	print 'new column `SaveThrAngularPage` already exists in table TBL_temposheet_head';

go
 
 
UPDATE TBL_APP_LIST_ELM SET ELM_REF ='DELIVERY_DONE',name ='DELIVERY_DONE' WHERE
--ROW_ID = 68484656 AND
 ELM_REF ='BALANCE_T' AND list_elm2app_list 
IN (SELECT ROW_ID FROM TBL_APP_LIST WHERE list_ref ='SETTLEMENT_STATUS')

go
UPDATE TBL_APP_LIST_ELM SET ELM_REF ='RTO_T',NAME ='RTO' WHERE
--ROW_ID = 805308379 AND 
ELM_REF ='CHEQUE_T' AND list_elm2app_list 
IN (SELECT ROW_ID FROM TBL_APP_LIST WHERE list_ref ='SETTLEMENT_STATUS')
go

UPDATE TBL_APP_LIST_ELM SET list_elm2app_list =0 WHERE
--ROW_ID = 805308378 AND 
ELM_REF ='CASH_T' AND list_elm2app_list 
IN (SELECT ROW_ID FROM TBL_APP_LIST WHERE list_ref ='SETTLEMENT_STATUS')
go


if (select  top 1 1 from tbl_app_config_Var where var_name ='JWF_GST_STATE_COMPARE')<>1 
begin 
--delete from tbl_app_config_var where var_name ='JWF_GST_STATE_COMPARE' 
insert into tbl_app_config_Var values ((select max(row_id) +1 from TBL_APP_CONFIG_VAR),'JWF_GST_STATE_COMPARE',0,0,0,1,
268435604,268435612,268435610,'',getdate(),getdate(),'')

end

go
if (select    top 1 1 from tbl_app_config_Var where var_name ='JWF_BUS_ACC_STATE')<>1 
begin 
--delete from tbl_app_config_var where var_name ='JWF_BUS_ACC_STATE'
insert into tbl_app_config_Var values ((select max(row_id) +1 from TBL_APP_CONFIG_VAR),'JWF_BUS_ACC_STATE',0,0,0,1,
268435604,268435612,268435610,'',getdate(),getdate(),'')
end
go

if (select  top 1 1 from tbl_app_config_Var where var_name ='JWF-BUS-ACC-STATE')<>1 
begin 
--delete from tbl_app_config_var where var_name ='JWF-BUS-ACC-STATE'

insert into tbl_app_config_Var values ((select max(row_id) +1 from TBL_APP_CONFIG_VAR),'JWF-BUS-ACC-STATE',0,0,0,1,
268435604,268435612,268435610,'',getdate(),getdate(),'')
end
go

 