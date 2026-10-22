IF EXISTS (
    SELECT 1 
    FROM sys.procedures 
    WHERE name = 'lgt_sp_isvehiclereadytoload'
)
    DROP PROCEDURE lgt_sp_isvehiclereadytoload;
GO
 --lgt_sp_isvehiclereadytoload '268436325','268438285'
CREATE PROCEDURE lgt_sp_isvehiclereadytoload
    @sLoginBranch INT,
    @sRtoNo INT
	--,@lhsCode int =-1
AS
BEGIN
    SET NOCOUNT ON;
	declare @Isroute int;
   select @Isroute= def_value  from TBL_APP_CONFIG_VAR where var_name ='IsRouteComp'
  
    DECLARE @nVehicleReadyToload INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS', 'ReadyForLoading');
	--select @nVehicleReadyToload
	--select vehicle2branch,* from TBL_VEHICLE_MASTER where rto_no='MH12UM8229'

    DECLARE @nVehicleParked INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS', 'PARKED');
    DECLARE @LhsStatusInitaited INT = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS', 'INITIATED');
	
	--select @nVehicleReadyToload,@nVehicleParked;
	--select * from TBL_APP_LIST_ELM where name like'%ini%'
	--select * from TBL_APP_LIST where row_id =268435466
	--select * from TBL_LHS_HEAD where lhs_no='2500200241'
    -- Find vehicle info
    SELECT TOP 1
        v.rto_no,
        lhs.lhs_no AS LhsNo,
		ale.name as VehicleStatus,
        b.branch_name AS BranchName
   
    FROM tbl_vehicle_master v
    LEFT JOIN TBL_LHS_HEAD lhs ON lhs.row_id = v.row_id2lhs_Head
    LEFT JOIN tbl_branch b ON v.vehicle2branch = b.row_id
    LEFT JOIN TBL_APP_LIST_ELM ale ON v.veh_status2app_list_elm = ale.row_id
    WHERE
	(v.row_id = @sRtoNo
      AND (
            v.veh_status2app_list_elm != @nVehicleReadyToload and v.row_id2lhs_Head is not  Null and v.vehicle2branch is not  Null 
            --AND NOT (
            --    v.veh_status2app_list_elm = @nVehicleParked
            --    AND v.vehicle2branch = @sLoginBranch
            --)
          )
		  and @Isroute=1)
		--and (@lhsCode <>-1 and lhs.lhs_status2app_elm=@LhsStatusInitaited) ;
END
GO

-- select row_id2lhs_Head,veh_status2app_list_elm,vehicle2branch, * from TBL_VEHICLE_MASTER where rto_no='HR55AN2462'
--select * from TBL_APP_LIST_ELM where row_id=269435579

