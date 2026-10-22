/* 
   Date         : 25-07-2024
   SP Name      : lgt_sp_updateVehicleStatus
   Description   : Update 'tbl_vehicle_master' data from GDM and LHS called from NEW post save only
                 taken over from usp_updateVehicleStatus.sql
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_updateVehicleStatus' and type = 'P')
begin
   drop procedure lgt_sp_updateVehicleStatus;
end

go

create procedure lgt_sp_updateVehicleStatus(
   @sContext varchar(5),
   @nGdmRowId int,
   @nLhsRowId int
)   
as
begin
   declare @nVehicleStatusRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','VEH_IN_TRANSIT_DSBOARD');
  declare @nCurrentBranchRowId int = 0, @dTransitionDate datetime2 = null, @sTransitionStatus varchar(50) ='';  
   declare @nVehicleRowId int = 0;
   
   -- Called from GDM post save only for new GDM
   if (upper(@sContext) = 'GDM') begin
      select 
         @nCurrentBranchRowId = gdm_create2branch, @dTransitionDate = create_date, @nVehicleRowId = gdm_vehicle2vehicle,
         @sTransitionStatus = (select name from tbl_app_list_elm where row_id = @nVehicleStatusRowId)
      from tbl_gdm_head 
      where row_id = @nGdmRowId;
      
      /* To be confirmed - where veh_status2app_list_elm = 'ReadyForLoading' or veh_status2app_list_elm <> 'VEH_IN_TRANSIT_DSBOARD' */
      update tbl_vehicle_master 
      set 
        vehicle2branch = @nCurrentBranchRowId, 
        transitstatusdate = @dTransitionDate, 
        transitstatus = @sTransitionStatus 
       
      where row_id = @nVehicleRowId;      
   
   -- Called from LHS post save only for new LHS
   end else begin
      /* To be confirmed - a) Except 'row_id2lhs_head' no other field updateed from LHS b) where row_id2lhs_head <> @nLhsRowId */
      select 
         @nCurrentBranchRowId = lhs_curr_br2branch, @dTransitionDate = create_dt,
         @sTransitionStatus = (select name from tbl_app_list_elm where row_id = @nVehicleStatusRowId),
         @nVehicleRowId = veh_no2vehicle_master
      from tbl_lhs_head 
      where row_id = @nLhsRowId;
      
      update tbl_vehicle_master 
      set row_id2lhs_head = @nLhsRowId
	  ,veh_status2app_list_elm=@nVehicleStatusRowId
      where row_id = @nVehicleRowId;      
   end;             
end;

go

/*
   tbl_vehicle_master.vehicle2branch (field to be setup from new gdm)
   tbl_vehicle_master.row_id2lhs_head (field to be setup from new lhs)

   exec lgt_sp_updateVehicleStatus @sContext = 'GDM', @nGdmRowId = 971570100, @nLhsRowId = 268684585;
*/
