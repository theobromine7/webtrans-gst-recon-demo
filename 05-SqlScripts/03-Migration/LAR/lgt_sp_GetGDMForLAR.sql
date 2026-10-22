if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetGDMForLAR') and type = 'P')
begin
   drop procedure lgt_sp_GetGDMForLAR;
end

go

          
      
                
 
CREATE proc lgt_sp_GetGDMForLAR       
@nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int        
as          
begin try                          
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';            
Declare @LHS_STATUS_PARKED int;                          
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL                          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'                          
                          
Declare @LHS_STATUS_LHS_DISPATCHED int;                          
select @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL                          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                          
                        
Declare @GDM_OPS_STATUS_CLOSED int; select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL                          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'                
              
Declare @GDM_OPS_UNLOADING int; select @GDM_OPS_UNLOADING=ALM.row_id from TBL_APP_LIST AL                          
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                          
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='UNLOADING'               
                        
Declare @LHS_STATUS_INITIATED int;                            
select @LHS_STATUS_INITIATED=ALM.row_id from TBL_APP_LIST AL                            
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='INITIATED'                            
                            
                            
select @LHS_STATUS_LHS_DISPATCHED=ALM.row_id from TBL_APP_LIST AL                            
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='LHS_DISPATCHED'                          
                         
select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL                            
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list                            
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'             
          
          
          
          
select top (@nTopRows)   t3.row_id as Code,t3.gdm_id as Text,l.row_id as LHSHEADID,l.lhs_no,t3.reporting_date,t3.create_date          
          
FROM TBL_LHS_HEAD AS L inner join           
TBL_LHS_DET AS t2 on L.row_id=t2.lhs_det2lhs_head           
inner join TBL_GDM_HEAD t3 on t2.lhs_gdm2gdm_head=t3.row_id                                
WHERE (t3.gdm_to_br2branch=@sLoginBranchRowId   -- or  t3.gdm_from_br2branch=@sLoginBranchRowId  
)  
-- and L.lhs_curr_br2branch=@sLoginBranchRowId           
-- and (L.lhs_status2app_elm = @LHS_STATUS_PARKED                       
--)          
and t3.gdm_status2app_elm not in (@GDM_OPS_STATUS_CLOSED,          
@GDM_OPS_UNLOADING)          
          
 and t3.gdm_id like @sUserSearchText           
          
goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
                      
Normal_Exit:                      
                      
end try                          
begin catch                           
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
end catch;