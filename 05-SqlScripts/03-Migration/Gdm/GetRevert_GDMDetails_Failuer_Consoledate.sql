     if exists(select 1 from sys.objects where lower(name) = 'GetRevert_GDMDetails_Failuer_Consoledate' and type = 'P')
begin
   drop procedure GetRevert_GDMDetails_Failuer_Consoledate;
end

go      
  --  select * from tbl_gdm_head where gdm_id='2316700451'    
CREATE procedure GetRevert_GDMDetails_Failuer_Consoledate         
-- GetRevert_GDMDetails_Failuer_Consoledate '809294067','Insert',''      
@gdm_id varchar(max)  ,    
@mode varchar(max)=null ,    
@lr_row_id  varchar(max)=null      
as          
begin          
  if @mode='Insert'     
  begin    
  delete from TBL_DOC_TOAVOID_DBgdm where foc_obj_id=42 and foc_row_id=@gdm_id          
          
update TBL_LR_HEAD set lr_ops_status2app_elm=(select top(1) row_id from TBL_APP_LIST_ELM where elm_ref='BOOKING')          
where row_id in (select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id)          
and lr_frm2branch=lr_current_br2site           
          
update TBL_LR_HEAD set lr_ops_status2app_elm=(select top(1) row_id from TBL_APP_LIST_ELM where elm_ref='CROSSING')          
where row_id in (select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id)          
and lr_frm2branch<>lr_current_br2site and lr_current_br2site<>lr_to2branch          
          
delete from TBL_GDM_DETAILS where gdm_det2gdm_head=@gdm_id          
          
delete from TBL_GDM_HEAD where row_id=@gdm_id          
  end      
      
    
          
end    
    
--select * from tbl_nms where tbl_id =42    
    
--select * from TBL_GDM_HEAD where row_id=809294089