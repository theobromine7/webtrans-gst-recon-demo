set quoted_identifier on

/* TBL_PURCHASE_ORDER_HEAD */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'gst_type2app_elm'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add gst_type2app_elm int null;
	print 'new column gst_type2app_elm added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column gst_type2app_elm already exists in table TBL_PURCHASE_ORDER_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'item_nature2app_elm'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add item_nature2app_elm int null;
	print 'new column item_nature2app_elm added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column item_nature2app_elm already exists in table TBL_PURCHASE_ORDER_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'sup_bill_no'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add sup_bill_no varchar null;
	print 'new column sup_bill_no added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column sup_bill_no already exists in table TBL_PURCHASE_ORDER_HEAD';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'remarks'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add remarks varchar null;
	print 'new column remarks added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column remarks already exists in table TBL_PURCHASE_ORDER_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'termsandcon'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add termsandcon varchar null;
	print 'new column termsandcon added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column termsandcon already exists in table TBL_PURCHASE_ORDER_HEAD';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'Sup_bill_date'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add Sup_bill_date datetime2 null;
	print 'new column Sup_bill_date added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column Sup_bill_date already exists in table TBL_PURCHASE_ORDER_HEAD';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'uploadimg_cnt'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add uploadimg_cnt int null;
	print 'new column uploadimg_cnt added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column uploadimg_cnt already exists in table TBL_PURCHASE_ORDER_HEAD';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PURCHASE_ORDER_HEAD'
	and   lower(a.name) = 'attachment_id'
)
begin
	alter table TBL_PURCHASE_ORDER_HEAD add attachment_id varchar(300) null;
	print 'new column attachment_id added in table TBL_PURCHASE_ORDER_HEAD';
end else
	print 'new column attachment_id already exists in table TBL_PURCHASE_ORDER_HEAD';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PO_ATTACHMENT'
	and   lower(a.name) = 'linked_dt'
)
begin
	alter table TBL_PO_ATTACHMENT add linked_dt DATETIME2 null;
	print 'new column linked_dt added in table TBL_PO_ATTACHMENT';
end else
	print 'new column linked_dt already exists in table TBL_PO_ATTACHMENT';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='supplier_contact2partyContact',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='state_2state',@DataType='int',@IsNullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='rounding_amount',@DataType='float',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='createdby_user',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='updatedby_user',@DataType='int',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='createdby_branch',@DataType='varchar(100)',@IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_PURCHASE_ORDER_HEAD',@ColumnName='updatedby_branch',@DataType='varchar(100)',@IsNullable=1;

IF EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'Tbl_Purchase_Order_Details'
    AND COLUMN_NAME = 'quantity'
)
BEGIN
    ALTER TABLE Tbl_Purchase_Order_Details
    ALTER COLUMN quantity int NULL;
END



-- sup_bill_no
IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'sup_bill_no' 
    AND Object_ID = Object_ID('Tbl_Purchase_Order_Head')
)
BEGIN
    ALTER TABLE Tbl_Purchase_Order_Head 
    ALTER COLUMN sup_bill_no VARCHAR(200) NULL;
END
GO

-- remarks
IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'remarks' 
    AND Object_ID = Object_ID('Tbl_Purchase_Order_Head')
)
BEGIN
    ALTER TABLE Tbl_Purchase_Order_Head 
    ALTER COLUMN remarks VARCHAR(500) NULL;
END
GO

-- termsandcon
IF EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'termsandcon' 
    AND Object_ID = Object_ID('Tbl_Purchase_Order_Head')
)
BEGIN
    ALTER TABLE Tbl_Purchase_Order_Head 
    ALTER COLUMN termsandcon VARCHAR(1000) NULL;
END
GO