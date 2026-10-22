if exists(select 1 from sys.objects where lower(name) = lower('lgt_UpdateDISPATCHEDLHS') and type = 'P')
begin
   drop procedure lgt_UpdateDISPATCHEDLHS;
end

go

          
      
CREATE proc lgt_UpdateDISPATCHEDLHS (@LoginBranch int, @LHSId int) as begin      
--declare @LoginBranch int, @LHSId int; --set @LoginBranch=268436473; --set @LHSId=268530918;       
if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch)     
begin       
update tbl_LHS_route_seq set dispatched_datetime=GETDATE() where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch     
end       
Declare @LHS_STATUS_DISPATCHED int;      
select @LHS_STATUS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'  Declare @LHS_STATUS_PARKED int;      
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL      
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list      
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'     
update TBL_LHS_HEAD set lhs_state2app_elm=@LHS_STATUS_DISPATCHED,lhs_status2app_elm=@LHS_STATUS_DISPATCHED,lhs_curr_br2branch=@LoginBranch     
where row_id=@LHSId    

declare @lhs_final_br2branch int,  @veh_no2vehicle_master int          
   select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@LHSId

  Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARD int;    
   Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt varchar(50);    
  select top 1 @VehicleStatusVEH_IN_TRANSIT_DSBOARD=e.row_id,@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='VEH_IN_TRANSIT_DSBOARD';     
    
 update TBL_VEHICLE_MASTER set     
                               
                               
 TransitStatus=@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt,                            
 veh_status2app_list_elm=@VehicleStatusVEH_IN_TRANSIT_DSBOARD 
 where ROW_ID = @veh_no2vehicle_master 

end 


