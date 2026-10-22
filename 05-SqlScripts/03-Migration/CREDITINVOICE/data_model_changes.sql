 --update TBL_APP_CONFIG_VAR set def_value='http://37.27.143.246:8998' where var_name ='MEDIAAPIURL'

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
	and   lower(a.name) = lower('receiverno')
)
begin
	alter table TBL_BILL_SUBMISSION 
	add  receiverno bigint
	print 'new column `receiverno` added in table TBL_BILL_SUBMISSION';
end else
	print 'new column `receiverno` already exists in table TBL_BILL_SUBMISSION';
go 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_VMASTER')
	and   lower(a.name) = lower('APIEntry')
)
begin
	alter table TBL_VMASTER 
	add  APIEntry int
	print 'new column `APIEntry` added in table TBL_VMASTER';
end else
	print 'new column `APIEntry` already exists in table TBL_VMASTER';
go 

if not exists (select * from tbl_app_List where list_ref ='BILLSUBMISSION')
begin 
	insert into tbl_app_List (row_id,name,list_ref,createdate,updatedate)
		select (select max(row_id) + 1 from tbl_app_List) as row_id 
		, 'BILLSUBMISSION' as name, 'BILLSUBMISSION' as	list_ref, getdate() as	createdate, getdate()	updatedate

end 

declare @nApplist int;
select @nApplist=row_id from tbl_app_List where list_ref ='BILLSUBMISSION'
if not exists (select * from tbl_app_List_elm where list_elm2app_list= @nApplist and elm_ref ='SUBMITTED_BILLING')
begin 
	insert into tbl_app_List_elm (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate)
		select (select max(row_id) + 1 from tbl_app_List_elm) as row_id 
		, 'SUBMITTED' as name, 1 as pos, 'SUBMITTED_BILLING' as	elm_ref, 1 is_default, 1 as active, @nApplist list_elm2app_list, null as statname, getdate() as	createdate, getdate()	updatedate
		
end 
if not exists (select * from tbl_app_List_elm where list_elm2app_list= @nApplist and elm_ref ='ACKNOWLEDGED_BILLING')
begin 
	insert into tbl_app_List_elm (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate)
		select (select max(row_id) + 1 from tbl_app_List_elm) as row_id 
		, 'ACKNOWLEDGED' as name, 2 as pos, 'ACKNOWLEDGED_BILLING' as	elm_ref, 0 is_default, 1 as active, @nApplist list_elm2app_list, null as statname, getdate() as	createdate, getdate()	updatedate
		
end 

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('discount')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  discount float
	print 'new column `Discount` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `Discount` already exists in table TBL_CHALLEN_HEAD_SALES';
go 
/* new field (1) in TBL_CHALLEN_HEAD_SALES */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('transport_mode2app_elm')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add transport_mode2app_elm int null
	print 'new column `transport_mode2app_elm` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `transport_mode2app_elm` already exists in table TBL_CHALLEN_HEAD_SALES';
go

/* new field (1) in TBL_CHALLEN_HEAD_SALES */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('roundup')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add roundup float null
	print 'new column `roundup` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `roundup` already exists in table TBL_CHALLEN_HEAD_SALES';
go

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_DETAILS_SALES')
	and   lower(a.name) = lower('grand_Total')
)
begin
	alter table TBL_CHALLEN_DETAILS_SALES 
	add  grand_Total float
	print 'new column `grand_Total` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `grand_Total` already exists in table TBL_CHALLEN_HEAD_SALES';
go 

/* new field (1) in TBL_BUS_CUST  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BUS_CUST')
	and   lower(a.name) = lower('BillingCriteria')
)
begin
	alter table TBL_BUS_CUST 
	add  BillingCriteria varchar(30)
	print 'new column `BillingCriteria` added in table TBL_BUS_CUST';
end else
	print 'new column `BillingCriteria` already exists in table TBL_BUS_CUST';
go 


/* new field (1) in TBL_BUS_CUST  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BUS_CUST')
	and   lower(a.name) = lower('billingcriteria2app_elm')
)
begin
	alter table TBL_BUS_CUST 
	add  billingcriteria2app_elm int
	print 'new column `BillingCriteria` added in table TBL_BUS_CUST';
end else
	print 'new column `BillingCriteria` already exists in table TBL_BUS_CUST';
go 



/* new field (1) in TBL_BUS_CUST  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BUS_CUST')
	and   lower(a.name) = lower('sezunit')
)
begin
	alter table TBL_BUS_CUST 
	add  sezunit varchar(30)
	print 'new column `sezunit` added in table TBL_BUS_CUST';
end else
	print 'new column `sezunit` already exists in table TBL_BUS_CUST';
go 


/* new field (1) in tbl_app_list  */ 

IF NOT EXISTS (SELECT TOP 1 1 FROM tbl_app_list WHERE list_ref ='BILLINGCRITERIA')  
BEGIN
DECLARE @MXID  INT = (select max(row_id) +1 from tbl_app_list)
--SELECT @MXID
insert into tbl_app_list (row_id,name,list_ref,createdate,updatedate) values(@MXID, 'BILLINGCRITERIA','BILLINGCRITERIA',GETDATE(),NULL)

insert into tbl_app_list_ELM (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate)
values(
(select max(row_id)+1from tbl_app_list_ELM), 'ONBOOKING',1,'ONBOOKING',1,1,@MXID,NULL,GETDATE(),NULL)

insert into tbl_app_list_ELM (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate)
values(
(select max(row_id)+1from tbl_app_list_ELM), 'ONDELIVERY',2,'ONDELIVERY',0,1,@MXID,NULL,GETDATE(),NULL)

insert into tbl_app_list_ELM (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate) values(
(select max(row_id)+1from tbl_app_list_ELM), 'ONPOD',3,'ONPOD',0,1,@MXID,NULL,GETDATE(),NULL)

PRINT 'BILLINGCRITERIA created successfully'

END

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('IRNNo')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  IRNNo varchar(30)
	print 'new column `IRNNo` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `IRNNo` already exists in table TBL_CHALLEN_HEAD_SALES';
go 


/* new field (1) in Tbl_bus_acc  */ 

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('Tbl_bus_acc')
	and   lower(a.name) = lower('GSTCategory')
)
begin
	alter table Tbl_bus_acc 
	add  GSTCategory int
	print 'new column `GSTCategory` added in table Tbl_bus_acc';
end else
	print 'new column `GSTCategory` already exists in table Tbl_bus_acc';

	go

	/* new field (1) in TBL_CHALLEN_DETAILS_SALES  */ 

	if not exists (
        select 1
        from sys.columns a, sys.objects b
        where a.object_id = b.object_id
        and   lower(b.name) = lower('TBL_CHALLEN_DETAILS_SALES')
        and   lower(a.name) = lower('Discount')
)
begin
        alter table TBL_CHALLEN_DETAILS_SALES 
        add  Discount float
        print 'new column `Discount` added in table TBL_CHALLEN_DETAILS_SALES';
end else
        print 'new column `Discount` already exists in table TBL_CHALLEN_DETAILS_SALES';
		go

	/* new field (1) in tbl_chrG_head  */ 

	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_chrg_head')
	and   lower(a.name) = lower('IsDedChrg')
)
begin
	alter table tbl_chrg_head 
	add  IsDedChrg INT
	print 'new column `IsDedChrg` added in table tbl_chrg_head';
end else
	print 'new column `IsDedChrg` already exists in table tbl_chrg_head';
go 


		if not exists (select 1 from tbl_chrG_head where chrg_code ='@DSC')  
begin
	insert tbl_chrg_head (row_id,title,chrg_code,income_ledger,expens_ledger,chrg_income2ledger,chrg_expenses2ledger,chrg_diff_active,IsDedChrg) 
	values(
	(select max(row_id)+1 from tbl_chrg_head ),	'DISCOUNT',	'@DSC',	'','',		268546262,	268546263,	0	,NULL)
	print 'added discount chrghead'
end

/* new field (1) in TBL_BILL_SUBMISSION  */ 

	 if not exists (
        select 1
        from sys.columns a, sys.objects b
        where a.object_id = b.object_id
        and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
        and   lower(a.name) = lower('bill_sub_status2app_elm')
)
begin
        alter table TBL_BILL_SUBMISSION 
        add  bill_sub_status2app_elm varchar(250)
        print 'new column `bill_sub_status2app_elm` added in table TBL_BILL_SUBMISSION';
end else
        print 'new column `bill_sub_status2app_elm` already exists in table TBL_BILL_SUBMISSION';
	go


/* new field (1) in TBL_BILL_SUBMISSION  */ 

		 if not exists (
        select 1
        from sys.columns a, sys.objects b
        where a.object_id = b.object_id
        and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
        and   lower(a.name) = lower('Bill_sub_ack_Date')
)
begin
        alter table TBL_BILL_SUBMISSION 
        add  Bill_sub_ack_Date datetime
        print 'new column `Bill_sub_ack_Date` added in table TBL_BILL_SUBMISSION';
end else
        print 'new column `Bill_sub_ack_Date` already exists in table TBL_BILL_SUBMISSION';
		go 


/* new field (1) in TBL_BILL_SUBMISSION  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
	and   lower(a.name) = lower('receivername')
)
begin
	alter table TBL_BILL_SUBMISSION 
	add  receivername  varchar(250)
	print 'new column `receivername` added in table TBL_BILL_SUBMISSION';
end else
	print 'new column `receivername` already exists in table TBL_BILL_SUBMISSION';
go 


/* new field (1) in TBL_BILL_SUBMISSION  */ 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
	and   lower(a.name) = lower('IsAcknowledgement ')
)
begin
	alter table TBL_BILL_SUBMISSION 
	add  IsAcknowledgement int
	print 'new column `IsAcknowledgement ` added in table TBL_BILL_SUBMISSION';
end else
	print 'new column `IsAcknowledgement ` already exists in table TBL_BILL_SUBMISSION';
go 

/* new field (1) in TBL_BILL_SUBMISSION  */ 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
	and   lower(a.name) = lower('AwbNo')
)
begin
	alter table TBL_BILL_SUBMISSION 
	add  AwbNo varchar(250)
	print 'new column `AwbNo ` added in table TBL_BILL_SUBMISSION';
end else
	print 'new column `AwbNo` already exists in table TBL_BILL_SUBMISSION';
go 

/* new field (1) in TBL_BILL_SUBMISSION  */ 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BILL_SUBMISSION')
	and   lower(a.name) = lower('isFinal')
)
begin
	alter table TBL_BILL_SUBMISSION 
	add  isFinal  int
	print 'new column `isFinal ` added in table TBL_BILL_SUBMISSION';
end else
	print 'new column `isFinal` already exists in table TBL_BILL_SUBMISSION';
go 



/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 

 if not exists (
        select 1
        from sys.columns a, sys.objects b
        where a.object_id = b.object_id
        and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
        and   lower(a.name) = lower('chal_for2billingState')
)
begin
        alter table TBL_CHALLEN_HEAD_SALES 
        add  chal_for2billingState int
        print 'new column `chal_for2billingState` added in table TBL_CHALLEN_HEAD_SALES';
end else
        print 'new column `chal_for2billingState` already exists in table TBL_CHALLEN_HEAD_SALES';
		go 


	/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 

		if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('isSubmitted')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  isSubmitted int
	print 'new column `isSubmitted` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `isSubmitted` already exists in table TBL_CHALLEN_HEAD_SALES';

	go 

		/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('grand_Total')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  grand_Total float
	print 'new column `grand_Total` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `grand_Total` already exists in table TBL_CHALLEN_HEAD_SALES';
go 


	
	/* new field (1) in tbl_app_list_elm  */ 

	if not exists(select 1 from tbl_app_list_elm where elm_Ref ='REVERT')
BEGIN
 
insert into tbl_app_list_elm (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate) values((
select max(row_id) +1 from tbl_app_list_elm),'REVERT',5,'REVERT',9,1,268435462,NULL,GETDATE(),GETDATE())
END

	/* new field (1) in tbl_app_list_elm  */ 

if not exists(select 1 from tbl_app_list_elm where elm_Ref ='CANCEL_BILL')
BEGIN 
	insert into tbl_app_list_elm (row_id,name,pos,elm_ref,is_default, active,list_elm2app_list,statname,createdate,updatedate) values((
	select max(row_id) +1 from tbl_app_list_elm),'CANCEL_BILL',6,'CANCEL_BILL',0,1,268435462,NULL,GETDATE(),GETDATE())
END


	/* new field (1) in TBL_BUS_ACC  */ 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BUS_ACC')
	and   lower(a.name) = lower('InvoiceNumberSchema')
)
begin
	alter table TBL_BUS_ACC 
	add  InvoiceNumberSchema int
	print 'new column `InvoiceNumberSchema` added in table TBL_BUS_ACC';
end else
	print 'new column `InvoiceNumberSchema` already exists in table TBL_BUS_ACC';
go 


--------------CREATE INDEX---------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    INNER JOIN sys.tables t ON i.object_id = t.object_id
    WHERE 
        t.name = 'tbl_bus_cust' -- Table name
        AND c.name = 'billingcriteria2app_elm' -- Column name
        AND i.name = 'IX_billingcriteria2app_elm' -- Index name (optional, but recommended)
)
BEGIN
    -- Create the index if it doesn't exist
    CREATE NONCLUSTERED INDEX IX_billingcriteria2app_elm
    ON tbl_bus_cust (billingcriteria2app_elm);

    PRINT 'Index IX_billingcriteria2app_elm created successfully.';
END
ELSE
BEGIN
    PRINT 'Index IX_billingcriteria2app_elm already exists.';
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    INNER JOIN sys.tables t ON i.object_id = t.object_id
    WHERE 
        t.name = 'tbl_bus_cust' -- Table name
        AND c.name = 'billing_station2branch' -- Column name
       -- AND i.name = 'IX_billingcriteria2app_elm' -- Index name (optional, but recommended)
)
BEGIN
    -- Create the index if it doesn't exist
    CREATE NONCLUSTERED INDEX IX_billing_station2branch
    ON tbl_bus_cust (billing_station2branch);

    PRINT 'Index IX_billing_station2branch created successfully.';
END
ELSE
BEGIN
    PRINT 'Index IX_billing_station2branch already exists.';
END
GO

IF NOT EXISTS (
    SELECT i.*
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    INNER JOIN sys.tables t ON i.object_id = t.object_id
    WHERE 
        t.name = 'tbl_lr_head' -- Table name
        AND c.name = 'lr_created_at2branch' -- Column name
        --AND i.name = 'IX_created_at2branch' -- Index name (optional, but recommended)
)
BEGIN
    -- Create the index if it doesn't exist
    CREATE NONCLUSTERED INDEX IX_created_at2branch
    ON tbl_lr_head (lr_created_at2branch);

    PRINT 'Index IX_created_at2branch created successfully.';
END
ELSE
BEGIN
    PRINT 'Index IX_created_at2branch already exists.';
END
GO


IF NOT EXISTS (
    SELECT i.*
    FROM sys.indexes i
    INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
    INNER JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
    INNER JOIN sys.tables t ON i.object_id = t.object_id
    WHERE 
        t.name = 'tbl_lr_head' -- Table name
        AND c.name = 'creation_dt' -- Column name
        
)
BEGIN
    -- Create the index if it doesn't exist
    CREATE NONCLUSTERED INDEX IX_creation_dt
    ON tbl_lr_head (creation_dt);

    PRINT 'Index IX_creation_dtcreated successfully.';
END
ELSE
BEGIN
    PRINT 'Index IX_creation_dt already exists.';
END
GO

/* new field (1) in TBL_BUS_CUST  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('cgstPEr')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  cgstPEr float
	print 'new column `cgstPEr` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `cgstPEr` already exists in table TBL_CHALLEN_HEAD_SALES';
go 

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('SgstPEr')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  SgstPEr float
	print 'new column `SgstPEr` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `SgstPEr` already exists in table TBL_CHALLEN_HEAD_SALES';
go 

/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('IgstPEr')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  IgstPEr float
	print 'new column `IgstPEr` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `IgstPEr` already exists in table TBL_CHALLEN_HEAD_SALES';
go 

--
/* new field (1) in TBL_CHALLEN_HEAD_SALES  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('issez')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  issez INT 
	print 'new column `issez` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `issez` already exists in table TBL_CHALLEN_HEAD_SALES';
go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_CHALLEN_HEAD_SALES')
	and   lower(a.name) = lower('bill_currunt_branch')
)
begin
	alter table TBL_CHALLEN_HEAD_SALES 
	add  bill_currunt_branch INT 
	print 'new column `bill_currunt_branch` added in table TBL_CHALLEN_HEAD_SALES';
end else
	print 'new column `bill_currunt_branch` already exists in table TBL_CHALLEN_HEAD_SALES';
go

/* new field (1) in TBL_BUS_CUST  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_BUS_CUST')
	and   lower(a.name) = lower('Bill_Report_Name')
)
begin
	alter table TBL_BUS_CUST 
	add  Bill_Report_Name varchar(30)
	print 'new column `Bill_Report_Name` added in table TBL_BUS_CUST';
end else
	print 'new column `Bill_Report_Name` already exists in table TBL_BUS_CUST';
go 

/* new field (1) in TBL_ADDRESS  */ 
 if not exists (
        select 1
        from sys.columns a, sys.objects b
        where a.object_id = b.object_id
        and   lower(b.name) = lower('TBL_ADDRESS')
        and   lower(a.name) = lower('address2bus_cust')
)
begin
        alter table TBL_ADDRESS 
        add  address2bus_cust int
        print 'new column `address2bus_cust` added in table TBL_ADDRESS';
end else
        print 'new column `address2bus_cust` already exists in table TBL_ADDRESS';
		go 


/* new field (1) in tbl_state  */ 
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_state')
	and   lower(a.name) = lower('STATE_ALFA_CODE')
)
begin
	alter table tbl_state 
	add  STATE_ALFA_CODE varchar(30)
	print 'new column `STATE_ALFA_CODE` added in table tbl_state';
end else
	print 'new column `STATE_ALFA_CODE` already exists in table tbl_state';
go
