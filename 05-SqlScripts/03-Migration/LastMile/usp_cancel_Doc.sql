if exists(select 1 from sys.objects where lower(name) = lower('usp_cancel_Doc') and type = 'P')
begin
 drop procedure usp_cancel_Doc;
end
go


CREATE proc [dbo].[usp_cancel_Doc]  
@docTypeTbl_id int,--cs = 1001 , Drs = 269  
@docRowid int  
as   
--select * from tbl_nms where name like 'temposheet%'  
--create table  tb_candoc ( docTypeTbl_id int,--cs = 1001 , Drs = 269  
-- docRowid int,tdate datetime)  
  
insert into tb_candoc values ( @docTypeTbl_id  ,--cs = 1001 , Drs = 269  
@docRowid,getdate()  ) 
 
  declare @nDeliveredStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');  
  declare @nUnloadedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED'); 
--  SELECT @nUnloadedStatusRowId
--select * from tbl_app_list_elm where row_id = @nUnloadedStatusRowId

if @docTypeTbl_id =1001 --cs  
  
begin    
 declare @f_objid as int =isnull((select  _f_obj_id  
 from tbl_challen_head_sales where row_id =@docRowid),0)  
 declare @DocLRrowid as int=0  
 if @f_objid =20   
 begin   
  select  top 1 @DocLRrowid = chal_for2challr_head from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head   
  = @docRowid  
 end  
  
  update tbl_lr_head set lr_ops_status2app_elm = @nUnloadedStatusRowId where row_id in (select chal_for2challr_head   
  from TBL_CHALLEN_DETAILS_SALES where   chal_for2chal_head in  (@docRowid))  
  and lr_ops_status2app_elm = @nDeliveredStatusRowId   
  --delete from TBL_CHALLEN_HEAD_SALES where row_id in (@docRowid)  
  update TBL_CHALLEN_HEAD_SALES set chal_note ='cancelled'  where row_id in (@docRowid)  
   delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in  (@docRowid)   
  delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in  (@docRowid)  
    
  if @DocLRrowid >0 begin  
  
   delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in  
  (select row_id from TBL_vmaster where _f_row_id =  (@DocLRrowid) and _f_obj_id in (@f_objid))  
  delete from TBL_vmaster where _f_row_id = @DocLRrowid and _f_obj_id = @f_objid  
  end  
  else  
  begin  
   delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in  
  (select row_id from TBL_vmaster where _f_row_id =  (@docRowid) and _f_obj_id in (@f_objid))  
  delete from TBL_vmaster where _f_row_id = @docRowid and _f_obj_id = @f_objid  
  end  
  
  --select * from tbl_vmaster where vch_remarks like '%CS00037222%'  
end  
if  @docTypeTbl_id =269--temposheet  
begin   
  declare    @temporowid int ,@drsset as int  
  select @temporowid =@docRowid  
   update tbl_lr_head set lr_ops_status2app_elm = @nUnloadedStatusRowId where row_id   
   in (select lr2lr_head from TBL_settlement_detail where set_for2ts_head  = @temporowid)  
  and lr_ops_status2app_elm = @nDeliveredStatusRowId  
  
  set @drsset= ( select row_id from TBL_Settlement_Head where set_for2ts_head = @temporowid  )  
  delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster   
  in (select row_id from TBL_vmaster where _f_row_id = @drsset and _f_obj_id = 273)  
    
  delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster   
  in ( select row_id from tbl_vmaster where _f_row_id in   
  (select ts_challen2challen_head from TBL_TEMPOSHEET_det   
   where ts_det2ts_head =@temporowid) and _f_obj_id =1001)  
    
  delete from TBL_vmaster where _f_row_id = @drsset and _f_obj_id = 273  
  delete from tbl_vmaster where _f_row_id in   
  (select ts_challen2challen_head from TBL_TEMPOSHEET_det   
  where ts_det2ts_head =@temporowid) and _f_obj_id =1001  
   --select * from tbl_app_list_elm where row_id in (268435475,268435643,268435479)  
   
  delete from TBL_TEMPOSHEET_HEAD where row_id =@docRowid  
  delete from TBL_CHALLEN_HEAD_SALES where row_id in (select ts_challen2challen_head from TBL_TEMPOSHEET_det where ts_det2ts_head =@temporowid)  
  delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in (select ts_challen2challen_head from TBL_TEMPOSHEET_det where ts_det2ts_head =@temporowid)   
  delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in (select ts_challen2challen_head from TBL_TEMPOSHEET_det where ts_det2ts_head =@temporowid)    
  delete from TBL_TEMPOSHEET_det where ts_det2ts_head =@temporowid  
   
   
  delete from TBL_Settlement_Head where set_for2ts_head = @temporowid  
  delete from TBL_settlement_detail where set_for2ts_head  = @temporowid  
     
  
  
end  
  