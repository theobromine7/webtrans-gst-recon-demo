if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectVehicleWithVendorTds') and type = 'P')
	drop procedure lgt_sp_SelectVehicleWithVendorTds;

go	
    --  lgt_sp_SelectVehicleWithVendorTds 20000000,'%%','%%','%%','268436325'

create procedure [dbo].[lgt_sp_SelectVehicleWithVendorTds] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginBranchRowId varchar(15)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	declare @nObjectActiveRowId int = (
			select b.row_id
			from tbl_app_list_elm b, tbl_app_list a
			where b.list_elm2app_list = a.row_id
			and   upper(a.list_ref) = 'OBJECT_STATUS'
			and   upper(b.elm_ref) = 'ACTIVE'
		);
	declare @sVehicleReadyRefText varchar(30) = 'READYFORLOADING';
	declare @nVehicleReadyRowId int = (select row_id from tbl_app_list_elm where upper(elm_ref) = @sVehicleReadyRefText);
	declare @Isroute int;
   select @Isroute= def_value  from TBL_APP_CONFIG_VAR where var_name ='IsRouteComp'
	
	declare @nVehicleReadyToload int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');
   --select @nVehicleReadyToload
   declare @nVehicleParked int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','PARKED');
	select top (2000)
		a.row_id as Code, a.rto_no as Text, b.row_id as VehicleType_Code, b.type_id as VehicleType_Text, 		
		c.row_id as VehicleNature_Code, c.elm_ref as VehicleNature_Text,
		a.veh_status2app_list_elm as VehicleStatus_Code,
			(select elm_ref from tbl_app_list_elm where row_id = a.veh_status2app_list_elm) as VehicleStatus_Text,
		isnull(d.gst_cust_wise,0) as IsGstApplicable,			
		d.row_id as VehicleVendor_Code, d.cust_name as VehicleVendor_Text,		
		a.driver2drivermaster as Driver_Code,
		isnull((select top (1) employee.name from tbl_employee_master employee with (nolock)
		        where employee.row_id = a.driver2drivermaster), '') as Driver_Text,
		isnull((select top (1) employee.mobile from tbl_employee_master employee with (nolock)
		        where employee.row_id = a.driver2drivermaster), '') as DriverNumber,
		--(
		--	select tds_master.tds
		--	from tbl_tds_master tds_master, tbl_vendor_tdsnature vendor_tdsnature, tbl_tds_nature tds_nature
		--	where tds_master.tds_master2tds_nature = tds_nature.row_id
		--	and   vendor_tdsnature.tdsvendor2tds_nature = tds_nature.row_id
		--	and   vendor_tdsnature.tdsvendor2app_elm = @nObjectActiveRowId
		--	and   vendor_tdsnature.tdsvendor2bus_cust = a.veh_vendor2account
		--	and   tds_master.effectivedate >= format(getdate(), 'yyyy-MM-dd')
		--) as TdsPercentage	
		--isnull(d.tds2tds_mastr,0) as TdsPercentage

		isnull((select taxrate from tbl_tds_master tds where tds.row_id=d.tds2tds_mastr ),0) as TdsPercentage
	from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d
	where a.vehicle2vehicle_type = b.row_id 
	and   a.vehicle_ownership2app_elm = c.row_id
	and   a.veh_vendor2account = d.row_id
	--and   a.row_id2lhs_Head is null
	--and   a.vehicle2branch = cast(@sLoginBranchRowId as int)
	and   a.veh_cond_status2app_elm = @nObjectActiveRowId
	and   a.rto_no like @sUserSearchText
	--and (a.veh_status2app_list_elm =@nVehicleReadyToload  or  (a.veh_status2app_list_elm = @nVehicleParked  and a.vehicle2branch = cast(@sLoginBranchRowId as int))) ;
--	AND (
--  @isroute != 1
--  OR ((a.veh_status2app_list_elm = @nVehicleReadyToload)OR (a.veh_status2app_list_elm = @nVehicleParked AND a.vehicle2branch = CAST(@sLoginBranchRowId AS INT))
--  )
--)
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
	exec lgt_sp_SelectVehicleWithVendorTds @nTopRows = 100000, @sUserSearchText = '%MH12%', @sUmbrellaSearchText='',@sExcludeRowIds='';
	go
*/
