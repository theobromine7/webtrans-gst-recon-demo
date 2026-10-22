if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_DeleteCashInvoice') and type = 'P')
begin
   drop procedure lgt_sp_DeleteCashInvoice;
end

go
    
      
--DECLARE @get VARCHAR(20);          
          
--EXEC lgt_sp_DeleteCashInvoice          
--  268435724,          
-- @get output          
          
--SELECT @get          
--lgt_sp_DeleteCashInvoice                     
CREATE proc [dbo].[lgt_sp_DeleteCashInvoice]                    
@nEntityRowId int,@CancelNote varchar(50) , @ReturnVal int output                   
as                    
begin                    
Declare @Retval int,@f_obj_id int  
set @f_obj_id=1001  
set @Retval=0                  
if exists (select top 1 row_id from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId)                
begin    
if exists (select top 1 row_id from TBL_CHALLEN_DETAILS_SALES   where chal_for2chal_head=@nEntityRowId)                
begin   
declare @UNLOADED int  
select @UNLOADED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_OPS_STATUS' and elm_ref = 'UNLOADED'  
update tbl_lr_head set lr_ops_status2app_elm = @UNLOADED where row_id in (select  chal_for2challr_head from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head=@nEntityRowId)  
delete from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId   
end  
if exists (select top 1 row_id from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId)                
begin  
delete from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId  
end  
if exists(select top 1 row_id from TBL_VMASTER   where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id)                    
begin     
declare @vmaster_row_id int  
select @vmaster_row_id=row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id                    
                 
if exists(select top 1 row_id from TBL_VOUCHER_DETAIL  where voucherdetail2vmaster=@vmaster_row_id)                       
begin                      
delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id                              
end  
delete from  TBL_VMASTER  where row_id= @vmaster_row_id      
end    
declare @CANCELLED int  
select @CANCELLED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_OPS_STATUS' and elm_ref = 'CANCELLED'  
update tbl_challen_head_Sales set chal_status = @CANCELLED,reserv2=@CancelNote where row_id= @nEntityRowId  
  
set @Retval=1  
end                    
                   
set @ReturnVal= @Retval                    
end 
go


