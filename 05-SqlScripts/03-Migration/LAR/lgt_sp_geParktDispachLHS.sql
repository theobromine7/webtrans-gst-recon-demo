SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

   -- lgt_sp_geParktDispachLHS 268436378,'%%',''
CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_geParktDispachLHS]  
(@LoginBranchID int,  
@sUmbrellaSearchText varchar(30)  
,@sLhsSearchDate varchar(50)   
)                            
as  
--declare
-- @LoginBranchID int=268436362,
--@sUmbrellaSearchText varchar(30)='2601500013%'

begin                           
Declare @days int;          
set @days=200;          
Declare @LHS_STATUS_PARKED int;                            
select top 1 @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST  AL  with(nolock)                          
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'                            
                            
Declare @LHS_STATUS_LHS_DISPATCHED int;                            
select top 1 @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL with(nolock)                           
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                            
     
   Declare @GDM_STATUS_LHS_DISPATCHED int;                            
select top 1 @GDM_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL with(nolock)                           
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='DISPATCH'                            
      
  
Declare @GDM_OPS_STATUS_CLOSED int;       
select top 1 @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL with(nolock)                           
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'                  
                
Declare @GDM_OPS_UNLOADING int;       
select top 1 @GDM_OPS_UNLOADING=ALM.row_id from TBL_APP_LIST AL with(nolock)                          
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='UNLOADING'                 
                          
                          
                          
                          
 Declare @LHS_STATUS_INITIATED int;                              
select top 1  @LHS_STATUS_INITIATED=ALM.row_id from TBL_APP_LIST AL with(nolock)                              
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                              
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='INITIATED'                              
                              
                              
select top 1 @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL with(nolock)                            
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                              
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                            
                           
select top 1 @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL with(nolock)                          
inner join TBL_APP_LIST_ELM ALM with(nolock) on AL.row_id=ALM.list_elm2app_list                              
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'     
  
declare @IsRoute int;    
--set @IsRoute=1;    
select top 1 @IsRoute=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='IsRouteComp'    
  if (@IsRoute=1 or    @IsRoute=2)
      begin    
    
  declare @tblLHS table(                                
[row_id] [int] primary key NOT NULL,    
 [lhs_no] [varchar](30) NULL,    
 [create_dt] [datetime2](7) NULL,    
 [lhs_org_br2branch] [int] NULL,    
 [lhs_curr_br2branch] [int] NULL,    
 [lhs_status2app_elm] [int] NULL,    
 [lhs_final_br2branch] [int] NULL,    
 [veh_no2vehicle_master] [int] NULL,    
 [seqNO] [int] NULL  ,   
 [DriverName][varchar](300) NULL,    
 [DriverContact] [varchar](300) NULL   
)      
    
insert into @tblLHS ([row_id],[lhs_no],[create_dt],[lhs_org_br2branch],[lhs_curr_br2branch],[lhs_status2app_elm],[lhs_final_br2branch],[veh_no2vehicle_master],[seqNO],[DriverName], [DriverContact] )    
    
select  LH.[row_id],LH.[lhs_no],LH.[create_dt],LH.[lhs_org_br2branch],LH.[lhs_curr_br2branch],LH.[lhs_status2app_elm],LH.[lhs_final_br2branch],LH.[veh_no2vehicle_master],LHRS.seq_no ,LH.driver_name,LH.driver_contact 
from TBL_LHS_HEAD LH CROSS APPLY (
    select top (1) R.seq_no, R.lhs_via_br_2branches
    from TBL_LHS_ROUTE_SEQ R
    where R.lhs_route2lhs_head = LH.row_id
      and R.lhs_via_br_2branches = @LoginBranchID
      and R.dispatched_datetime is null
    order by R.seq_no, R.row_id
) LHRS    
where ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                               
or (LH.lhs_status2app_elm = @GDM_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID))    
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days and LHRS.lhs_via_br_2branches=@LoginBranchID    
 and convert(date,LH.create_dt) >'01/25/2025'    
    
      select distinct ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                              
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,    
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt , max(ldata.GDMIds) as GDMIds,max(ldata.UnloadSpace) as UnloadSpace,max(ldata.CurrentLoad) as CurrentLoad from (    
    
select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                         
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                      
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                      
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                             
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text  
,                               
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                             
FROM TBL_LHS_DET AS t2 with(nolock) inner join TBL_GDM_HEAD t3 with(nolock) on t2.lhs_gdm2gdm_head=t3.row_id                                                   
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID  AND (t3.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND t3.gdm_status2app_elm <> @GDM_OPS_UNLOADING)                                         
FOR XML PATH('')), 1, 1, '') AS GDMIds ,lh.DriverContact,lh.DriverName ,      
--''as GDMIds,      
0 as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)                  
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                                
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt from @tblLHS LH  inner join  TBL_VEHICLE_MASTER VM with(nolock)                                
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                               
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)  on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)                                
on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)        
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                                
 on ALE.row_id=LH.lhs_status2app_elm where  GH1.gdm_to_br2branch=@LoginBranchID     
 --and ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                               
 --or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID))    
 and (GH1.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND GH1.gdm_status2app_elm <> @GDM_OPS_UNLOADING)        
     
         
          
            
 and 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end     
   
  
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days     and convert(date,LH.create_dt) >'01/25/2025'        
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity,                              
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,    
LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                              
ALE.name,LH.create_dt      ,LH.DriverContact,LH.DriverName   
    
----order by LH.create_dt desc      
union all    
select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                         
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                      
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                      
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                             
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text, STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                             
FROM TBL_LHS_DET AS t2 with(nolock) inner join TBL_GDM_HEAD t3 with(nolock) on t2.lhs_gdm2gdm_head=t3.row_id                                                   
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID  AND (t3.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND t3.gdm_status2app_elm <> @GDM_OPS_UNLOADING)                                         
FOR XML PATH('')), 1, 1, '') AS GDMIds   ,  LH.DriverContact,LH.DriverName,                            
0 as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)                  
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                                
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad  ,LH.create_dt    
from @tblLHS LH  inner join  TBL_VEHICLE_MASTER VM with(nolock)                                
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                               
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id     
  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)                               
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                                
 on ALE.row_id=LH.lhs_status2app_elm     
 --inner join TBL_LHS_ROUTE_SEQ LRQ  with(nolock) on LRQ.lhs_route2lhs_head=LH.row_id and LRQ.lhs_via_br_2branches=@LoginBranchID    
 where      
 --((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                               
 --or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID))     
 --and Exists (select top 1 a.row_id from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.lhs_via_br_2branches=@LoginBranchID )    
-- and LRQ.lhs_via_br_2branches=@LoginBranchID    
  LH.seqNO >  (isnull((select top 1  a.seq_no from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.parked_datetime is not null order by row_id desc),0))    
    
 and LH.lhs_org_br2branch <>@LoginBranchID    
 and 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end       
    
  
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'         
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity,                              
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                              
ALE.name,LH.create_dt  ,LH.DriverContact,LH.DriverName  
) as ldata     
    
group by ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                              
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,    
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt   ,ldata.DriverName,ldata.DriverContact                           
    
order by ldata.create_dt desc       
    
    
declare @tblLHS_dis table(                                
[row_id] [int] primary key NOT NULL,    
 [lhs_no] [varchar](30) NULL,    
 [create_dt] [datetime2](7) NULL,    
 [lhs_org_br2branch] [int] NULL,    
 [lhs_curr_br2branch] [int] NULL,    
 [lhs_status2app_elm] [int] NULL,    
 [lhs_final_br2branch] [int] NULL,    
 [veh_no2vehicle_master] [int] NULL,    
 [seqNO] [int] NULL  ,   
 [DriverName][varchar](300) NULL,    
 [DriverContact] [varchar](300) NULL   
)      
    
insert into @tblLHS_dis ([row_id],[lhs_no],[create_dt],[lhs_org_br2branch],[lhs_curr_br2branch],[lhs_status2app_elm],[lhs_final_br2branch],[veh_no2vehicle_master],[seqNO], [DriverName],[DriverContact] )    
    
select  LH.[row_id],LH.[lhs_no],LH.[create_dt],LH.[lhs_org_br2branch],LH.[lhs_curr_br2branch],LH.[lhs_status2app_elm],LH.[lhs_final_br2branch],LH.[veh_no2vehicle_master],LHRS.seq_no 
,LH.driver_name,LH.driver_contact from TBL_LHS_HEAD LH CROSS APPLY (
    select top (1) R.seq_no, R.lhs_via_br_2branches
    from TBL_LHS_ROUTE_SEQ R
    where R.lhs_route2lhs_head = LH.row_id
      and R.lhs_via_br_2branches = @LoginBranchID
    order by case when R.parked_datetime is not null and R.dispatched_datetime is null then 0
                  when R.parked_datetime is not null then 1 else 2 end,
             R.seq_no desc, R.row_id desc
) LHRS    
where     
  (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                          
) and lh.lhs_curr_br2branch=@LoginBranchID   and LHRS.lhs_via_br_2branches=@LoginBranchID  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days     
    
    
    
    
         select distinct ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity, ldata.DriverName,ldata.DriverContact  ,                          
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,    
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt , max(ldata.GDMIds) as GDMIds,max(ldata.UnloadSpace) as UnloadSpace,max(ldata.CurrentLoad) as CurrentLoad from (    
    
select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                          
isnull(VT.carry_capacity,0)  as Capacity,  LH.DriverContact,LH.DriverName,                  
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                     
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                    
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                     
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                          
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                         
FROM TBL_LHS_DET AS t2  with(nolock)  inner join TBL_GDM_HEAD t3  with(nolock)  on t2.lhs_gdm2gdm_head=t3.row_id                                  
WHERE t2.lhs_det2lhs_head = LH.row_id  and t3.gdm_to_br2branch=@LoginBranchID                                         
FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                           
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                            
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from @tblLHS_dis LH   inner join  TBL_VEHICLE_MASTER VM with(nolock)                            
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)             
on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)  on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)                            
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                            
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                            
GH1.gdm_to_br2branch=@LoginBranchID and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                          
) and lh.lhs_curr_br2branch=@LoginBranchID              
 and 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end    
    
  
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days   and convert(date,LH.create_dt) >'01/25/2025'        
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                          
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                          
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt   ,  LH.DriverContact,LH.DriverName                    
-- order by LH.create_dt desc                
union    
select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                          
isnull(VT.carry_capacity,0)  as Capacity,  LH.DriverContact,LH.DriverName,                    
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                     
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                    
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                     
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                          
'' AS GDMIds,   0 as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                           
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                            
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from @tblLHS_dis LH   inner join  TBL_VEHICLE_MASTER VM with(nolock)                            
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id    inner join TBL_BRANCH FB with(nolock)                            
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                            
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                            
--  Exists (select top 1 a.row_id from TBL_LHS_ROUTE_SEQ a where a.lhs_route2lhs_head=LH.row_id and a.lhs_via_br_2branches=@LoginBranchID )    
-- and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                          
--) and lh.lhs_curr_br2branch=@LoginBranchID              
 --and     
 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end       
    
  
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'       
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                          
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                          
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt ,  LH.DriverContact,LH.DriverName  ) as ldata    
    
group by ldata.RowId,ldata.lHSNo,ldata.RTONo,ldata.VehicleType,ldata.Capacity,                              
ldata.FromBranch_Code,ldata.FromBranch_Text,ldata.ToBranch_Code,ldata.ToBranch_Text,ldata.CurrentBranch_Code,ldata.CurrentBranch_Text ,    
ldata.LHSStatus_Code,ldata.LHSStatus_Text,ldata.create_dt  ,ldata.DriverName,ldata.DriverContact                            
    
order by ldata.create_dt desc        
      end    
      else    
      begin  
--	  DECLARE @ParentBranch INT;

--SELECT @ParentBranch = ISNULL(rep_branch2branch, row_id)
--FROM tbl_branch
--WHERE row_id = @LoginBranchID;
---- Create temp table
--IF OBJECT_ID('tempdb..#BranchHierarchy') IS NOT NULL
--    DROP TABLE #BranchHierarchy;

--CREATE TABLE #BranchHierarchy (row_id INT);

--;WITH BranchHierarchy AS
--(
--    SELECT row_id
--    FROM tbl_branch
--    WHERE row_id = @ParentBranch

--    UNION ALL

--    SELECT b.row_id
--    FROM tbl_branch b
--    INNER JOIN BranchHierarchy bh 
--        ON b.rep_branch2branch = bh.row_id
--)
--INSERT INTO #BranchHierarchy
--SELECT row_id FROM BranchHierarchy;
DECLARE @IsCOntringbranchwise INT = 0;

SELECT @IsCOntringbranchwise = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'LGT_IS_CONTROLING_BRANCHWISE_LAR';


DECLARE @ParentBranch INT;

SELECT @ParentBranch = ISNULL(rep_branch2branch, row_id)
FROM tbl_branch
WHERE row_id = @LoginBranchID;


-- Create temp table
IF OBJECT_ID('tempdb..#BranchHierarchy') IS NOT NULL
    DROP TABLE #BranchHierarchy;

CREATE TABLE #BranchHierarchy (row_id INT);


--
IF (@IsCOntringbranchwise = 1)
BEGIN
    ;WITH BranchHierarchy AS
    (
        SELECT row_id
        FROM tbl_branch
WHERE row_id = @ParentBranch

        UNION ALL

        SELECT b.row_id
        FROM tbl_branch b
        INNER JOIN BranchHierarchy bh 
            ON b.rep_branch2branch = bh.row_id
    )
    INSERT INTO #BranchHierarchy
    SELECT row_id FROM BranchHierarchy;
END
ELSE
BEGIN
    -- Only login branch
    INSERT INTO #BranchHierarchy (row_id)
    VALUES (@LoginBranchID);
END

select  LH.row_id as RowId ,LH.lhs_no as lHSNo,VM.rto_no as RTONo,VT.type_id as VehicleType ,isnull(VT.carry_capacity,0) as Capacity                       
,LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text                    
,LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                    
LH.lhs_curr_br2branch as CurrentBranch_Code , CB.branch_name as CurrentBranch_Text,                           
LH.lhs_status2app_elm as LHSStatus_Code,ALE.name as LHSStatus_Text, LH.driver_name,LH.driver_contact,                          
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                           
FROM TBL_LHS_DET AS t2 with(nolock) inner join TBL_GDM_HEAD t3 with(nolock) on t2.lhs_gdm2gdm_head=t3.row_id                                                 
WHERE t2.lhs_det2lhs_head = LH.row_id  
--and t3.gdm_to_br2branch=@LoginBranchID 
 and t3.gdm_to_br2branch IN (SELECT row_id FROM #BranchHierarchy)
AND (t3.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND t3.gdm_status2app_elm <> @GDM_OPS_UNLOADING)     
FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select isnull(sum(GH.gdm_weight),0) from TBL_LHS_DET LHD with(nolock)                
inner join TBL_GDM_HEAD GH with(nolock) on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                              
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt from TBL_LHS_HEAD LH with(nolock) inner join  TBL_VEHICLE_MASTER VM with(nolock)                              
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE                             
VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)  on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)                              
on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)  on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)                             
 on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)  on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)                              
 on ALE.row_id=LH.lhs_status2app_elm
 --where GH1.gdm_to_br2branch=@LoginBranchID
 WHERE GH1.gdm_to_br2branch IN (SELECT row_id FROM #BranchHierarchy)
 and ((LH.lhs_status2app_elm = @LHS_STATUS_INITIATED)                             
 or (LH.lhs_status2app_elm = @LHS_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @GDM_STATUS_LHS_DISPATCHED) or (LH.lhs_status2app_elm = @LHS_STATUS_PARKED and LH.lhs_curr_br2branch<>@LoginBranchID)) 
 and (GH1.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED AND GH1.gdm_status2app_elm <> @GDM_OPS_UNLOADING)     
    
       
        
          
 and 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end   
   
  
 and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days     and convert(date,LH.create_dt) >'01/25/2025'      
 group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,VT.carry_capacity, LH.driver_name,LH.driver_contact,                           
LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,CB.branch_name ,TB.branch_name,                            
ALE.name,LH.create_dt                            
order by LH.create_dt desc                          
                    
                          
select  LH.row_id as RowId,LH.lhs_no as lHSNo ,VM.rto_no as RTONo,VT.type_id as VehicleType,                          
isnull(VT.carry_capacity,0)  as Capacity,   LH.driver_name,LH.driver_contact,                 
LH.lhs_org_br2branch as FromBranch_Code,fb.branch_name as FromBranch_Text,                     
LH.lhs_final_br2branch as ToBranch_Code,TB.branch_name as ToBranch_Text,                    
LH.lhs_curr_br2branch as CurrentBranch_Code,CB.branch_name as CurrentBranch_Text                     
,LH.lhs_status2app_elm as LHSStatus_Code, ALE.name as LHSStatus_Text,                          
STUFF((SELECT ',' + CAST(t3.gdm_id+'|'+ cast(t3.gdm_status2app_elm as varchar)  AS VARCHAR)                                         
FROM TBL_LHS_DET AS t2  with(nolock)  inner join TBL_GDM_HEAD t3  with(nolock)  on t2.lhs_gdm2gdm_head=t3.row_id                                  
WHERE t2.lhs_det2lhs_head = LH.row_id  
--and t3.gdm_to_br2branch=@LoginBranchID    
and t3.gdm_to_br2branch   IN (SELECT row_id FROM #BranchHierarchy)                                       

FOR XML PATH('')), 1, 1, '') AS GDMIds,   sum(GH1.gdm_weight) as UnloadSpace, (select sum(GH.gdm_weight) from TBL_LHS_DET LHD with(nolock)  inner join                           
TBL_GDM_HEAD GH with(nolock)  on  LHD.lhs_gdm2gdm_head=GH.row_id where  LHD.lhs_det2lhs_head=LH.row_id and                            
(GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED and GH.gdm_status2app_elm <> @GDM_OPS_UNLOADING))  as CurrentLoad,LH.create_dt  from TBL_LHS_HEAD LH with(nolock)  inner join  TBL_VEHICLE_MASTER VM with(nolock)                            
on lh.veh_no2vehicle_master=VM.row_id inner join TBL_VEHICLE_TYPE VT with(nolock)  on VM.vehicle2vehicle_type=VT.row_id  inner join TBL_LHS_DET LHD1 with(nolock)                            
on  LHD1.lhs_det2lhs_head=LH.row_id  inner join TBL_GDM_HEAD GH1 with(nolock)  on  LHD1.lhs_gdm2gdm_head=GH1.row_id  inner join TBL_BRANCH FB with(nolock)                            
on FB.row_id=LH.lhs_org_br2branch inner join TBL_BRANCH TB with(nolock)  on TB.row_id=LH.lhs_final_br2branch inner join TBL_BRANCH CB with(nolock)                            
on CB.row_id=LH.lhs_curr_br2branch inner join TBL_APP_LIST_ELM ALE with(nolock)  on ALE.row_id=LH.lhs_status2app_elm where                            
--GH1.gdm_to_br2branch=@LoginBranchID
GH1.gdm_to_br2branch IN (SELECT row_id FROM #BranchHierarchy)
and (LH.lhs_status2app_elm = @LHS_STATUS_PARKED                          
) 
--and lh.lhs_curr_br2branch=@LoginBranchID  
and lh.lhs_curr_br2branch IN (SELECT row_id FROM #BranchHierarchy)  
and 1 = case                      
   when @sUmbrellaSearchText ='%' then 1                      
   when LH.lhs_no like @sUmbrellaSearchText then 1                      
   when VM.rto_no like @sUmbrellaSearchText then 1 
   else 0 
   end
    and 1 = case 
   WHEN ISNULL(@sLhsSearchDate, '') = '' THEN 1 
    WHEN CAST(LH.create_dt AS DATE) = CAST(@sLhsSearchDate AS DATE) THEN 1 
   else 0                      
  end         
   
  
  and DATEDIFF(day,LH.create_dt,GETDATE()) <=@days    and convert(date,LH.create_dt) >'01/25/2025'       
group by LH.row_id,LH.lhs_no,VM.rto_no,VT.type_id,                          
VT.carry_capacity,LH.lhs_org_br2branch,LH.lhs_final_br2branch,LH.lhs_curr_br2branch ,LH.lhs_status2app_elm,fb.branch_name ,                          
CB.branch_name ,TB.branch_name,ALE.name,LH.create_dt ,   LH.driver_name,LH.driver_contact                        
 order by LH.create_dt desc                           
    end    
     
     
 end 

GO
