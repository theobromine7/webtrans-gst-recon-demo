/* 
   Date          : 06-01-2026
   SP Name       : lgt_sp_gdm_register_summary
   Description   : Made copy of old SP as summary SP to display GDM detail (expanding LR wise rows) data to display on 
	                grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_gdm_register_summary' and type = 'P')
begin
   drop procedure lgt_sp_gdm_register_summary;
end;

go

create procedure lgt_sp_gdm_register_summary(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	@sVendorRowIds varchar(8000),
	@sVehicleRowIds varchar(8000),
	@sLoaderRowIds varchar(8000)	
)   
as
begin 
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY'),
		 @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID'),
		 @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	
	declare @nFrtRowId int = (select row_id from tbl_chrg_head where chrg_code = '@FRT'),
		@nAdvRowId int = (select row_id from tbl_chrg_head where chrg_code = '@ADV'),
		@nBalRowId int = (select row_id from tbl_chrg_head where chrg_code = '@BAL');

	-- GDM No	GDM Date	Entry Time	Veh no	Veh Type	Vehicle Nature	from Branch	To branch	Vendor	Loader Name	Supervisor	Cons. EWay Bill No
	
	declare @aGdmSummaryReport table (
		gdm_row_id int primary key,
		gdm_id varchar(50),
		create_date varchar(10),
		entry_date varchar(10),
		from_branch_row_id int,
		from_branch_name varchar(100),
		to_branch_row_id int,
		to_branch_name varchar(100),		
		rto_no varchar(30),
		vehicle_type_id varchar(50),
		vehicle_nature varchar(80),
		vehicle_vendor varchar(400),
		loader_name varchar(200),
		supervisor_name varchar(400),
		consolidated_eway_bill_nos varchar(500)
	);
	
	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');		
	
	insert into @aFromBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sFromBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);
	
	insert into @aToBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sToBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);	
	
	insert into @aGdmSummaryReport
	select
		gdm_head.row_id as gdm_row_id, gdm_head.gdm_id, 
		isnull(format(gdm_head.create_date, @sRwfDateFormat),'') as create_date,
		isnull(format(gdm_head.entry_date, @sRwfDateFormat),'') as entry_date,
		from_branch.row_id as from_branch_row_id, from_branch.branch_name as from_branch_name,
		to_branch.row_id as to_branch_row_id, to_branch.branch_name as to_branch_name,
		vehicle.rto_no, veh_type.type_id as vehicle_type_id, veh_nature.elm_ref as vehicle_nature, 
		veh_vendor.cust_name as vehicle_vendor,
		concat(contact.salutation, ' ', contact.fname, ' ', contact.lname) as loader_name,
		isnull(gdm_loader.cust_name,'') as supervisor_name,
		isnull(gdm_head.ConsolidateEwayBills,'') as consolidated_eway_bill_nos
	from tbl_gdm_head gdm_head
		inner join tbl_branch from_branch on gdm_head.gdm_from_br2branch = from_branch.row_id
		inner join tbl_branch to_branch on gdm_head.gdm_to_br2branch = to_branch.row_id
		inner join tbl_vehicle_master vehicle on gdm_head.gdm_vehicle2vehicle = vehicle.row_id
		inner join tbl_vehicle_type veh_type on gdm_head.gdm_vehicletype2vehicle_type = veh_type.row_id
		inner join tbl_app_list_elm veh_nature on gdm_head.gdm_veh_own2app_elm = veh_nature.row_id
		inner join tbl_bus_cust veh_vendor on gdm_head.gdm_veh2bus_cust = veh_vendor.row_id
		left outer join tbl_contact contact on gdm_head.loader2contact = contact.row_id
		left outer join tbl_bus_cust gdm_loader on gdm_head.gdm_loader2bus_cust = gdm_loader.row_id
	where gdm_head.create_date between @sFromDate and @sToDate;

	select * 	
	from @aGdmSummaryReport
	order by create_date; 
end;

go

/*
	exec lgt_sp_gdm_register_summary 
		@sFromDate = '2025-04-01', @sToDate = '2025-07-31', 
		@sUseAllData ='0',
		@sFromBranches = '100001077,100001756,268436227', @sToBranches = '368437135,100001077,268436502',
		@sVendorRowIds = '-1', @sVehicleRowIds = '-1', @sLoaderRowIds = '-1';		
*/	