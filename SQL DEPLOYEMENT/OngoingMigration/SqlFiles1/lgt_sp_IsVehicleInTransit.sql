if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_IsVehicleInTransit') and type = 'P')
	drop procedure lgt_sp_IsVehicleInTransit;	
	
go	

create procedure [dbo].[lgt_sp_IsVehicleInTransit] (
	@nVehicleRowId int
)
as    
begin
	declare @VehicleInTranEffDate varchar(10) = (
			select format(convert(datetime, def_value, 103),'yyyy/MM/dd') 
			from tbl_app_config_var 
			where upper(var_name) = 'VEH_INTRANSIT_EFFDATE'
		);

	declare @nNeedTransitCheck int = (
		select count(*)
		from tbl_vehicle_master a, tbl_app_list_elm b
		where a.veh_status2app_list_elm = b.row_id
		and   upper(b.elm_ref) <> 'READYFORLOADING'
		and   a.row_id = @nVehicleRowId
	);

	if (@nNeedTransitCheck < 1) 
		select '' as GdmId, '' as BranchName where 1 = 0;
	else 
		select top 1
			a.gdm_id as GdmId, b.branch_name as BranchName 
		from vw_LHSwithGDMLAR a, tbl_branch b
		where a.veh_no2vehicle_master = @nVehicleRowId
		and   a.create_dt > @VehicleInTranEffDate
		and   a.gdm_to_br2branch = b.row_id;
	end;

	select case when @nNeedTransitCheck > 0 then 'true' else 'false' end as IsVehicleInTransitStatus; 
go

/*
	exec lgt_sp_IsVehicleInTransit @nVehicleRowId = 268457130;  -- 268473746
	go
*/