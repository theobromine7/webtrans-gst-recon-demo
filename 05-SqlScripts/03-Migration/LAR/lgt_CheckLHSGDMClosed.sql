if exists(select 1 from sys.objects where lower(name) = lower('lgt_CheckLHSGDMClosed') and type = 'P')
begin
   drop procedure lgt_CheckLHSGDMClosed;
end

go

          
      
                
create proc lgt_CheckLHSGDMClosed    
(@LoginBranchID int,@LHSID int ,@IsOk int output)    
as begin    
set @IsOk=0;    
Declare @GDM_OPS_STATUS_CLOSED int;     
select @GDM_OPS_STATUS_CLOSED=ALM.row_id from TBL_APP_LIST AL        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list        
where AL.list_ref='GDM_OPS_STATUS' and ALM.elm_ref='GDM_STATUS_CLOSED'      
    
Declare @LHS_STATUS_PARKED int;        
select @LHS_STATUS_PARKED=ALM.row_id from TBL_APP_LIST AL        
inner join TBL_APP_LIST_ELM ALM on AL.row_id=ALM.list_elm2app_list        
where AL.list_ref='LHS_STATUS' and ALM.elm_ref='PARKED'        
    
if not exists( select top 1 GH.gdm_id from TBL_LHS_HEAD LH inner join TBL_LHS_DET LD on LH.row_id=LD.lhs_det2lhs_head    
inner join TBL_GDM_HEAD GH on GH.row_id=LD.lhs_gdm2gdm_head    
where LH.row_id=@LHSID and GH.gdm_to_br2branch=@LoginBranchID    
and GH.gdm_status2app_elm <> @GDM_OPS_STATUS_CLOSED)    
begin    
set @IsOk=1;    
end    
    
end


