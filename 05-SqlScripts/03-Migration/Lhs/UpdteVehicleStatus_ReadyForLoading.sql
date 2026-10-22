declare @nVehicleReadyToload int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');
  
update tbl_vehicle_master set  veh_status2app_list_elm=@nVehicleReadyToload where veh_status2app_list_elm is null;