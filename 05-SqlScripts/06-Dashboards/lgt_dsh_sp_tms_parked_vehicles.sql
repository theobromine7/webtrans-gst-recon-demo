/* 
   Date          : 26-02-2026, 06-04-2026
   SP Name       : lgt_dsh_sp_tms_parked_vehicles
   Description   : Parked vehicles list TMS portlet data fetching SP
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_parked_vehicles' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_parked_vehicles;
end

go

create procedure lgt_dsh_sp_tms_parked_vehicles(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)	
)   
as
begin 
	declare @aParkedVehicles table (
		vehicle_row_id int primary key,
		vehicle_rto_no varchar(40)
	);
	
	declare @nParkedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','PARKED');

	insert into @aParkedVehicles (vehicle_row_id, vehicle_rto_no) 
	select distinct
		a.veh_no2vehicle_master, b.rto_no
	from tbl_lhs_head a,  tbl_vehicle_master b
	where a.veh_no2vehicle_master = b.row_id
	and   a.lhs_curr_br2branch <> a.lhs_final_br2branch 
	and   a.lhs_curr_br2branch = @nLoggedInBranchRowId
	and   a.lhs_status2app_elm = @nParkedStatusRowId;

	select top 10 * from @aParkedVehicles;	
end;

go

/*
	exec lgt_dsh_sp_tms_parked_vehicles 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange ='';
*/	


