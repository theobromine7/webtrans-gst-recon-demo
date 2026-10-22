/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getVehicleVendors
   Description   : This SP will get all controlling branches
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getVehicleVendors' and type = 'P')
begin
   drop procedure lgt_sp_getVehicleVendors;
end

go

create procedure lgt_sp_getVehicleVendors(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sSelectOnlyActive varchar(1)
)   
as
begin 
	declare @nActiveStatusRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @nVehicleAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT');

	if (@sSelectOnlyActive = '1')
		select cast(a.row_id as varchar) as Code, a.cust_name as Text
		from tbl_bus_cust a
		where a.bc_type2app_elm = @nVehicleAgentRowId
		and   a.bc_status2app_elm = @nActiveStatusRowId
		order by a.cust_name;
	else 
		select cast(a.row_id as varchar) as Code, a.cust_name as Text
		from tbl_bus_cust a
		where a.bc_type2app_elm = @nVehicleAgentRowId
		order by a.cust_name;	
end;

go

/*
	exec lgt_sp_getVehicleVendors
		@nTopRows = 10000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText ='',
		@sExcludeRowIds = '';	
*/