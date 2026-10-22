/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_expected_vehicles
   Description   : Expected vehicles list TMS portlet data fetching SP
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_expected_vehicles' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_expected_vehicles;
end

go

create procedure lgt_dsh_sp_tms_expected_vehicles(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)	
)   
as
begin 
	declare @aExpectedVehicles table (
		vehicle_row_id int primary key,
		vehicle_rto_no varchar(40)
	);
	
	declare @nParkedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','PARKED');

	insert into @aExpectedVehicles (vehicle_row_id, vehicle_rto_no) 
	select distinct
		a.veh_no2vehicle_master, d.rto_no
	from tbl_lhs_head a, tbl_lhs_det b, tbl_gdm_head c, tbl_vehicle_master d, tbl_app_list_elm e
	where b.lhs_gdm2gdm_head = c.row_id
	and   b.lhs_det2lhs_head = a.row_id
	and   a.veh_no2vehicle_master = d.row_id
	and   c.gdm_status2app_elm = e.row_id
	and   e.elm_ref in ('LINK_TO_LHS','DISPATCH')
	and   c.gdm_to_br2branch = @nLoggedInBranchRowId;

	select * from @aExpectedVehicles;	
end;

go

/*
	exec lgt_dsh_sp_tms_expected_vehicles 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange ='';
*/	


