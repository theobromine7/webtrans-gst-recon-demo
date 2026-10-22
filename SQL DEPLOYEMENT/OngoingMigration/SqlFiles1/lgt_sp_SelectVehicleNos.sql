if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectVehicleNos') and type = 'P')
	drop procedure lgt_sp_SelectVehicleNos;

go	

create procedure [dbo].[lgt_sp_SelectVehicleNos] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin
	select top (@nTopRows)
		a.row_id as Code, a.rto_no as Text, 
		b.type_id as VehicleType,  c.elm_ref as VehicleNature, d.cust_name as VehicleVendor
	from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d
	where a.vehicle2vehicle_type = b.row_id 
	and   a.vehicle_ownership2app_elm = c.row_id
	and   a.veh_vendor2account = d.row_id
	order by a.rto_no;
end;


go
/*
	exec lgt_sp_SelectVehicleNos @nTopRows = 100000, @sUserSearchText = '%', @sUmbrellaSearchText='',@sExcludeRowIds='';
	go
*/