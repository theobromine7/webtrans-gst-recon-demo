if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectVehicleNoForStockTransfer') and type = 'P')
	drop procedure lgt_sp_SelectVehicleNoForStockTransfer;

go	

create procedure [dbo].[lgt_sp_SelectVehicleNoForStockTransfer] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)=null
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nVehicleActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');		
	declare @nVehicleReadyRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','READYFORLOADING');
	declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);
	declare @nVehicleReadyToload int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');
	declare @Isroute int;
   select @Isroute= def_value  from APP_CONFIG_VAR where var_name ='IsRouteComp'
   declare @nVehicleParked int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','PARKED');
	select top (@nTopRows)
		a.row_id as Code, a.rto_no as Text, b.row_id as VehicleType_Code, b.type_id as VehicleType_Text, 		
		c.row_id as VehicleNature_Code, c.name as VehicleNature_Text,
		a.veh_status2app_list_elm as VehicleStatus_Code, 
			(select name from tbl_app_list_elm where row_id = a.veh_status2app_list_elm) as VehicleStatus_Text,
		d.row_id as VehicleVendor_Code, d.cust_name as VehicleVendor_Text
	from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d
	where a.vehicle2vehicle_type = b.row_id 
	and   a.vehicle_ownership2app_elm = c.row_id
	and   a.veh_vendor2account = d.row_id
	and   a.veh_cond_status2app_elm = @nVehicleActiveRowId
	--and  (a.veh_status2app_list_elm =@nVehicleReadyToload  or  (a.veh_status2app_list_elm = @nVehicleParked  and a.vehicle2branch = cast(@sLoginBranchRowId as int))) 
--	AND (
--  @isroute != 1
--  OR ((a.veh_status2app_list_elm = @nVehicleReadyToload)OR (a.veh_status2app_list_elm = @nVehicleParked AND a.vehicle2branch = CAST(@sLoginBranchRowId AS INT))
--  )
--)


	and   a.rto_no like @sUserSearchText;
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go

/*
	exec lgt_sp_SelectVehicleNoForStockTransfer @nTopRows = 100000, @sUserSearchText = '%MH12%', @sUmbrellaSearchText='',@sExcludeRowIds='',@sLoginBranchRowId='268436333';
	go
*/