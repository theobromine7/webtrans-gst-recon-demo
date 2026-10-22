
 
if(OBJECT_ID('tbl_pre_contract_head') is null)
begin
Create  table tbl_pre_contract_head
(
row_id int not null primary key,
pre_contract_no varchar(20) null,
customer_gst_no varchar(20) null,
customer_id varchar(50) null,
customer_name varchar(100) null,
customer_address varchar(300) null,
cntr_start_date datetime2 null,
cntr_end_date datetime2 null,
cntr_effective_date datetime2 null,
cntr_status2app_elm int NULL,
cntr_Remark varchar(20) null,
cntr_created2bus_acc int null,
cntr_created2branch int null,
cntr_created2bus_dept int null,
created_date datetime null,
createdby int null,
modify_date datetime null,
modifyby int null,
approved_date datetime null,
approvedby int null,
approved_remark varchar(200) null,
IsDisableModify int null,
IsApproved bit null
)
    End
if(OBJECT_ID('tbl_pre_contract_details') is null)
begin
Create table tbl_pre_contract_details
(
row_id int not null primary key,
cntr_det2cntr_head int  not null,
frmbr2branch int null,
tobr2branch varchar(200) null,
units2app_elm int null,
items2app_elm int null,
pkg_type2app_elm int null,
freight_rate float null,
hamali_rate float null, 
door_delivery_rate float null, 
cone2bus_cust nvarchar(200) null,
vehi_type2app_elm int null,
created_date datetime null,
createdby int null,
modify_date datetime null,
modifyby int null 
)
End


Alter Table tbl_pre_contract_details
Add FromKm float null,
ToKm float null
  
Alter Table tbl_pre_contract_details
  Add
  cntfrmbr2branch int null,
  cnttobr2branch int null,
  genunits2app_elm int null

  IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('tbl_pre_contract_head')
      AND name = 'mobile_number'
)
BEGIN
    ALTER TABLE tbl_pre_contract_head
    ADD mobile_number VARCHAR(25) NULL;
    
    PRINT 'mobile_number Column added successfully';
END
ELSE
BEGIN
    PRINT  'mobile_number Column already exists';
END
--for expess charges
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('tbl_pre_contract_details')
      AND name = 'express_charges'
)
BEGIN
    ALTER TABLE tbl_pre_contract_details
    ADD express_charges float NULL;
    
    PRINT ' express_charges Column added successfully';
END
ELSE
BEGIN
    PRINT 'express_charges Column already exists';
END


