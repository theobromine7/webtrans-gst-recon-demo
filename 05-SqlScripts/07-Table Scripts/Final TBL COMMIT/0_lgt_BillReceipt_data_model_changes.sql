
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


--if not exists (
--	select 1
--	from sys.columns a, sys.objects b
--	where a.object_id = b.object_id
--	and   lower(b.name) = '[TBL_REFERENCE ]'
--	and   lower(a.name) = 'Ref_FromDocument'
--)
--begin
--	alter table [TBL_REFERENCE ] add Ref_FromDocument nvarchar(50);
--	print 'new column Ref_FromDocument added in table [TBL_REFERENCE ]';
--end else
--	print 'new column Ref_FromDocument already exists in table [TBL_REFERENCE ]';

--go


--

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
declare @recepitRowId int;
select @recepitRowId= isnull(row_id,0) from  TBL_APP_LIST where list_ref='RECEIPT_STATUS'
select * from TBL_APP_LIST_ELM where list_elm2app_list=@recepitRowId
if (@recepitRowId <> 0)
begin
IF NOT EXISTS
(SELECT 1 FROM TBL_APP_LIST_ELM WHERE list_elm2app_list = @recepitRowId  AND UPPER(elm_ref) = 'CANCEL'
)
BEGIN

    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos,elm_ref, is_default, active, list_elm2app_list, statname,createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM),
        'Cancel',
        (
            SELECT ISNULL(MAX(pos),0) + 1
            FROM TBL_APP_LIST_ELM
            WHERE list_elm2app_list = @recepitRowId
        ),
        'CANCEL', 0,  1, @recepitRowId,  'Cancel',    GETDATE(), GETDATE(),  0
    )
	PRINT 'CANCEL status inserted successfully'

END
ELSE
BEGIN
PRINT 'CANCEL status already exists'
END
end
GO

--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'currency2cur', @DataType   = 'int', @IsNullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'exhrate', @DataType   = 'float', @IsNullable = 1;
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
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'assignee_person2user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'assignee_person2user', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'is_posting_dn', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_Payment_receipts', @ColumnName = 'is_posting_dn', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_ledgers', @ColumnName = 'paymode2applist', @DataType   = 'int', @IsNullable = 1;


IF EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'TBL_BILL_CHALLANS_DET'
    AND COLUMN_NAME = 'deduction'
)
BEGIN
    ALTER TABLE TBL_BILL_CHALLANS_DET
    ALTER COLUMN deduction FLOAT NULL;
END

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

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'amt_for_pstng_det', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'row_id_onAcc_setl_amt', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_challans_det', @ColumnName = 'Setled_amt_onAcc_setl_amt', @DataType   = 'varchar(max)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipt_on_account_details', @ColumnName = 'set_amt_sup_bp', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipt_on_account_details', @ColumnName = 'balance_amt', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_bill_receipts', @ColumnName = 'is_super_biling', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'cancel_user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_RECEIPTS', @ColumnName = 'cancel_user', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_RECEIPTS', @ColumnName = 'updated_user', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BILL_RECEIPTS', @ColumnName = 'cancel_date', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_RECEIPTS', @ColumnName = 'cancel_date', @DataType   = 'datetime2', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_receipts_head', @ColumnName = 'cancel_user', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_HEAD', @ColumnName = 'cancel_user', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_receipts_head', @ColumnName = 'cancel_date', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_HEAD', @ColumnName = 'cancel_date', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_PAYMENT_HEAD', @ColumnName = 'updated_user', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_CHALLEN_HEAD_SALES', @ColumnName = 'is_not_allow', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_TEMPOSHEET_HEAD', @ColumnName = 'route2localroute', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_USER', @ColumnName = 'party2bus_cust', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_challen_head_sales', @ColumnName = 'chal_note', @DataType   = 'varchar(500)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = '[TBL_REFERENCE ]', @ColumnName = '_f_obj_id', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = '[TBL_REFERENCE ]', @ColumnName = '_f_row_id', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LR_HEAD', @ColumnName = 'pod_fwd_status2app_list_elm', @DataType   = 'INT', @IsNullable = 1;
 EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='pod_current_branch',@DataType='INT',@IsNullable=1;
  EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='con2bc_cust',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='is_used_fm',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_VEHICLE_MASTER',@ColumnName='driver2drivermaster',@DataType='INT',@IsNullable=1;
	
	    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_lhs_head',@ColumnName='driver2drivermaster',@DataType='INT',@IsNullable=1;



