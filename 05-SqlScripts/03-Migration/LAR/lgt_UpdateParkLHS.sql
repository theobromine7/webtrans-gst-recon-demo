if exists(select 1 from sys.objects where lower(name) = lower('lgt_UpdateParkLHS') and type = 'P')
begin
   drop procedure lgt_UpdateParkLHS;
end

go

          
  
    -- lgt_UpdateParkLHS 268436372,268564599

CREATE proc lgt_UpdateParkLHS         
(@LoginBranch int, @LHSId int)         
as begin          
        
declare @PreviousParkedBranch2Branch int,@ActualParkSequence int;         
set @PreviousParkedBranch2Branch=null;     
declare @DistanceBranch varchar(100);
if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch)         
begin          
   
select  top 1 @PreviousParkedBranch2Branch=lhs_via_br_2branches,@ActualParkSequence=ActualParkSequence from        
 tbl_LHS_route_seq  where lhs_route2lhs_head=@LHSId and parked_datetime is not null order by parked_datetime desc    
 
if(isnull(@PreviousParkedBranch2Branch,0)=0)         
begin       
    
select top 1 @PreviousParkedBranch2Branch=lhs_org_br2branch from tbl_lhs_head where row_id=@LHSId     
end 

 select  top 1 @DistanceBranch=Replace(Replace(cast(isnull(Distance,0) as varchar(100)),'m',''),'k','')  from Googel_dis_records_branchwise with(nolock) where         
Brfrow_id = @PreviousParkedBranch2Branch and Brtorow_id = @LoginBranch  

         
 update tbl_LHS_route_seq set PreviousParkedBranch2Branch=@PreviousParkedBranch2Branch,         
 ActualParkSequence=isnull(@ActualParkSequence,0)+1,parked_datetime=GETDATE(),actual_distance_traveled=CAST(isnull(@DistanceBranch,0) as float)        
 where lhs_route2lhs_head=@LHSId and lhs_via_br_2branches=@LoginBranch         
end         
else         
begin          
select  top 1 @PreviousParkedBranch2Branch=lhs_via_br_2branches,@ActualParkSequence=ActualParkSequence         
from tbl_LHS_route_seq where lhs_route2lhs_head=@LHSId and parked_datetime is not null order by parked_datetime desc         
      
 declare @TBL_LHS_ROUTE_SEQ_ID int;                             
SELECT @TBL_LHS_ROUTE_SEQ_ID=NEXT VALUE FOR seq_lhs_route_seq;     
    
if(isnull(@PreviousParkedBranch2Branch,0)=0)         
begin       
    
select top 1 @PreviousParkedBranch2Branch=lhs_org_br2branch from tbl_lhs_head where row_id=@LHSId     
end          
    
select  top 1 @DistanceBranch=Replace(Replace(cast(isnull(Distance,0) as varchar(100)),'m',''),'k','')  from Googel_dis_records_branchwise with(nolock) where         
Brfrow_id = @PreviousParkedBranch2Branch and Brtorow_id = @LoginBranch         
--lhs_route_add2branch last park branch if null them lhs head from branch         
insert into TBL_LHS_ROUTE_SEQ (row_id,linked_dt,seq_no,eta,lhs_route2lhs_head,lhs_route_add2branch,lhs_via_br_2branches,actual_distance_traveled,         
PreviousParkedBranch2Branch,ActualParkSequence,parked_datetime)         
values (@TBL_LHS_ROUTE_SEQ_ID,getdate(),isnull(@ActualParkSequence,0) +1,GETDATE(),@LHSId,        
@PreviousParkedBranch2Branch,@LoginBranch,CAST(isnull(@DistanceBranch,0) as float),@PreviousParkedBranch2Branch,isnull(@ActualParkSequence,0) +1        
,GETDATE())         
end          
Declare @LHS_STATUS_DISPATCHED int;          
select @LHS_STATUS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'          
Declare @LHS_STATUS_PARKED int;     

select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'  

update TBL_LHS_HEAD set lhs_state2app_elm=@LHS_STATUS_DISPATCHED,lhs_status2app_elm=@LHS_STATUS_PARKED,lhs_curr_br2branch=@LoginBranch        
where row_id=@LHSId  

 declare @lhs_final_br2branch int,  @veh_no2vehicle_master int          
   select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@LHSId

  Declare @VehicleStatusVEHICLE_DASHBOARD_PARKED int;    
   Declare @VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt varchar(50);    
  select top 1 @VehicleStatusVEHICLE_DASHBOARD_PARKED=e.row_id,@VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt=e.name from TBL_APP_LIST_ELM e with(nolock)                                 
 inner join TBL_APP_LIST a with(nolock) on                                 
 a.row_id=e.list_elm2app_list                                 
 where list_ref='VEHICLE_STATUS' and e.elm_ref='PARKED';   
 --   VEHICLE_STATUS  PARKED
       declare @nVehicleParked int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','PARKED');
	  
 update TBL_VEHICLE_MASTER set     
                               
 TransitStatus=@VehicleStatusVEHICLE_DASHBOARD_PARKEDtxt,                            
 veh_status2app_list_elm=@nVehicleParked ,
 vehicle2branch=@LoginBranch
 where ROW_ID = @veh_no2vehicle_master 
    
    
    
end 

