    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_DeleteCreditInvoice') and type = 'P')
begin
   drop procedure lgt_sp_DeleteCreditInvoice;
end

go

-- select * from TBL_CHALLEN_head_SALES where challen_id='MH-INV26-00012'
-- exec lgt_sp_DeleteCreditInvoice 1433,'IRN Cancelled'

CREATE proc [dbo].[lgt_sp_DeleteCreditInvoice]                          
@nEntityRowId int,@CancelNote varchar(50)                    
as                          
begin  
IF EXISTS
(
    SELECT 1
    FROM tbl_bill_challans_det
    WHERE bill_chal2challan = @nEntityRowId
      AND ISNULL(is_payment,0) = 0
)
BEGIN
    THROW 50001,
    'Payment Entry already exists for this Credit Invoice. Please Refresh.',
    1;
END;
Declare @Retval int,@f_obj_id int        
set @f_obj_id=1001        
set @Retval=0 
UPDATE TBL_LR_CHARGES SET lr_chrg_challan2challen= null WHERE  
 lr_chrg_challan2challen=@nEntityRowId 
if exists (select top 1 row_id from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId)                      
begin          
if exists (select top 1 row_id from TBL_CHALLEN_DETAILS_SALES   where chal_for2chal_head=@nEntityRowId)                      
begin         
   --LR HEAD UPDATE  
 update LH set LH.lr_ops_status2app_elm=CDS.last_lr_ops_status2app_elm,  
 lr_billing_status2app_elm=268435481
 FROM TBL_CHALLEN_DETAILS_SALES CDS            
 inner join tbl_lr_head LH on LH.row_id= CDS.chal_for2challr_head            
 WHERE CDS.chal_for2chal_head IN  (@nEntityRowId)       
   
   --LR CHARGES UPDATE

    update lhs set lhs.lr_chrg_challan2challen=NULL 

 FROM TBL_CHALLEN_HEAD_SALES CDS            
 inner join TBL_LR_CHARGES lhs on lhs.lr_chrg_challan2challen= CDS.row_id            
 WHERE CDS.ROW_ID IN  (@nEntityRowId) 

IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_DETAILS_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_DETAILS_SALES_LOG select * from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId   
END  
    
delete from TBL_CHALLEN_DETAILS_SALES  where chal_for2chal_head=@nEntityRowId         
end     
  
IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_HEAD_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_HEAD_SALES_LOG select * from TBL_CHALLEN_HEAD_SALES  where row_id=@nEntityRowId   
  
END  
  
if exists (select top 1 row_id from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId)                      
begin    
  
IF (EXISTS (SELECT *   
                 FROM INFORMATION_SCHEMA.TABLES   
                 WHERE TABLE_SCHEMA = 'dbo'   
                 AND  TABLE_NAME = 'TBL_CHALLEN_CHARGES_SALES_LOG'))  
BEGIN  
    insert into TBL_CHALLEN_CHARGES_SALES_LOG select * from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId   
  
END  
  
delete from TBL_CHALLEN_CHARGES_SALES  where chal_for2chal_head=@nEntityRowId        
end        
if exists(select top 1 row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id)                          
begin           
declare @vmaster_row_id int        
select @vmaster_row_id=row_id from TBL_VMASTER  where _f_row_id=@nEntityRowId and _f_obj_id=@f_obj_id                          
                       
--if exists(select top 1 row_id from TBL_VOUCHER_DETAIL  where voucherdetail2vmaster=@vmaster_row_id)                             
--begin                            
--delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id                                    
--end    
declare @challen_id varchar(500)  
select top 1 @challen_id=challen_id from tbl_challen_head_Sales with(nolock) where row_id=@nEntityRowId  
if exists(select top 1 row_id from [TBL_REFERENCE ]  where referenceid=@challen_id)                             
begin                            
--delete from [TBL_REFERENCE ] where referenceid=@challen_id  
delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from  TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id  )
end    
  if exists(select top 1 row_id from TBL_VOUCHER_DETAIL  where voucherdetail2vmaster=@vmaster_row_id)                             
begin                            
delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id                                    
end    
delete from  TBL_VMASTER  where row_id= @vmaster_row_id            
end          
declare @CANCELLED int        
select @CANCELLED=e.row_id  from tbl_app_list_elm e ,tbl_app_list a where e.list_elm2app_list =a.row_id  and a.list_ref = 'LR_BILLING_STATUS' and elm_ref = 'CANCEL_BILL'        
update tbl_challen_head_Sales set chal_status = @CANCELLED,reserv2=@CancelNote where row_id= @nEntityRowId        
        
set @Retval=1        
end                          
                         
                         
end       
    
    
    