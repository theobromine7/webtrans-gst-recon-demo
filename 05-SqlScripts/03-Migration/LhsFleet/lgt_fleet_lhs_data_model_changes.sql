/* 
	Date			: 19-12-2024
	Description	: All changes to Fleet & FTL LHS data model as needed for migration from ASPX to new architecture
*/
set quoted_identifier on

/* new fields to be added into 'tbl_lhs_head' */
declare @sLhsHeadNewFields varchar(2000) = 'lhs_type2app_list_elm,billing_party2bus_cust,consignor_name,consignee_name,to_area_city_distance,pay_type2app_list_elm,vendor_contact_name,vendor_contact_phone,customer_contact_name,customer_contact_phone,supervisor_name,item_description,invoice_no,invoice_date,invoice_amount,reference_no,quantity,meter_reading,advance_paid,advance_received';

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) in (select lower(val) from dbo.fn_String_To_Table(@sLhsHeadNewFields,',',1))
)
begin	
	alter table tbl_lhs_head
	add
		lhs_type2app_list_elm int null,
		billing_party2bus_cust int null,
		consignor_name varchar(400) null,
		consignee_name varchar(400) null,
		to_area_city_distance varchar(250) null,
		pay_type2app_list_elm int null,
		vendor_contact_name varchar(30) null,
		vendor_contact_phone varchar(15) null,
		customer_contact_name varchar(30) null,
		customer_contact_phone varchar(15) null,
		supervisor_name varchar(80),
		item_description varchar(250) null,
		invoice_no varchar(30) null,
		invoice_date datetime2 null,
		invoice_amount float null,
		reference_no varchar(100) null,
		quantity float null,
		meter_reading int null,
		advance_paid float null,
		advance_received float null;		
		
	print concat('new columns `',@sLhsHeadNewFields,'` added in table tbl_lhs_head');	
end else
	print concat('one or more or all new columns `', @sLhsHeadNewFields,'` already exists in table tbl_lhs_head');

go

/* new table tbl_fleet_diesel_entry - added */
if not exists (
	select 1 from sys.objects where type = 'U' and lower(name) = 'tbl_fleet_diesel_entry'	
) begin
	create table tbl_fleet_diesel_entry (
		row_id int primary key,
		diesel2lhs_head int null,
		rto_no2vehicle_master int not null,
		quantity float null,
		amount float null,
		pay_date datetime2 null,
		driver_name varchar(80) null,
		remarks varchar(300) null
	);
	print 'new table `tbl_fleet_diesel_entry` created';
end else
	print 'new table `tbl_fleet_diesel_entry` already exists';

go

/* new fields to be added into 'tbl_lr_head' */
declare @sLrHeadNewFields varchar(2000) = 'lr_head2fleet_lhs_head,consignor_name,consignee_name';

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) in (select lower(val) from dbo.fn_String_To_Table(@sLrHeadNewFields,',',1))
)
begin	
	alter table tbl_lr_head
	add
		lr_head2fleet_lhs_head int null,		
		consignor_name varchar(400) null,
		consignee_name varchar(400) null;
		
		print concat('All new columns `', @sLrHeadNewFields,'` added in table tbl_lr_head');
end else
	print concat('New columns `', @sLrHeadNewFields,'` already exists in table tbl_lr_head');

go

/* new field to be added into 'tbl_lr_charges' */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_charges'
	and   lower(a.name) = 'lr_charges2fleet_lhs_head'
)
begin	
	alter table tbl_lr_charges
	add
		lr_charges2fleet_lhs_head int null;		
		
		print 'new column `lr_charges2fleet_lhs_head` added in table tbl_lr_charges';	
end else
	print 'new column `lr_charges2fleet_lhs_head` already exists in table tbl_lr_charges';

go

/* new field to be added into 'tbl_gdm_head' */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'gdm_head2fleet_lhs_head'
)
begin	
	alter table tbl_gdm_head
	add
		gdm_head2fleet_lhs_head int null;		
		
		print 'new column `gdm_head2fleet_lhs_head` added in table tbl_gdm_head';	
end else
	print 'new column `gdm_head2fleet_lhs_head` already exists in table tbl_gdm_head';

go

/* Pradeep 13-03-2025 Create fleet related new indexes removed from here */

if not exists (
	select 1	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) = 'trip_distance'
)
begin	
	alter table tbl_lhs_head 
	add trip_distance float null;
	print 'new column `trip_distance` added in table tbl_lhs_head';	
end else
	print 'new column `trip_distance` already exists in table tbl_lhs_head';

go


/* =============================== Table not used in Fleet may be used by FTL ================
new table tbl_lhs_ftl_lr_links - is place holder and manage screen view for link to LR to be added into GDM 
which will be created/maintain in background i.e. during save */
/*
if not exists (
	select 1 from sys.objects where type = 'U' and lower(name) = 'tbl_fleet_ftl_lhs_lr_links'	
) begin
	create table tbl_fleet_ftl_lhs_lr_links (
		row_id int primary key,
		ftl_lr_links2lhs_head int not null,
		ftl_lr_links2lr_head int not null
	);
	print 'new table `tbl_fleet_ftl_lhs_lr_links` created';
end else
	print 'new table `tbl_fleet_ftl_lhs_lr_links` already exists';
*/

IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'LHS_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'LHS_TYPE', 'LHS_TYPE', NULL, NULL
    FROM tbl_app_list;
END




if not exists (
	select 1	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_APP_LIST_ELM'
	and   lower(a.name) = 'IsNOnGSTItem'
)
begin	
	alter table TBL_APP_LIST_ELM 
	add IsNOnGSTItem INT null;
	print 'new column `IsNOnGSTItem` added in table TBL_APP_LIST_ELM';	
end else
	print 'new column `IsNOnGSTItem` already exists in table TBL_APP_LIST_ELM';

go


-- Insert regulalr
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'REGULAR_LHS')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Regular', 1, 'REGULAR_LHS', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'LHS_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
-- fleet
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'FLEET_LHS')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Fleet', 1, 'FLEET_LHS', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'LHS_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
--ftl
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'FTL_LHS')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Ftl', 1, 'FTL_LHS', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'LHS_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END