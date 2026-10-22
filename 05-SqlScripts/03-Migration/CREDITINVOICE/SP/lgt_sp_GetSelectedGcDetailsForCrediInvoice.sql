     
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSelectedGcDetailsForCrediInvoice') and type = 'P')
begin
   drop procedure lgt_sp_GetSelectedGcDetailsForCrediInvoice;
end

go   
              
     
-- lgt_sp_GetSelectedGcDetailsForCrediInvoice 810281720       

         
CREATE procedure [dbo].[lgt_sp_GetSelectedGcDetailsForCrediInvoice](                                                      
 @nLrRowId int                                               
)                                                       
as                                                      
begin try                              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                        
   Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                    
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;                                                    
                                               
                    select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                  
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                 
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'              
               declare @lr_chrg_bp2app_elm int;                                
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'                                 
 Declare @PAID_Row_Id int , @TO_PAY_Row_ID int ;                    
  --set @PAID_Row_Id=268435464;  set @TO_PAY_Row_ID=268435463;                                               
         select top 1 @TO_PAY_Row_ID=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'                
   select top 1 @PAID_Row_Id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='PAID'            
                 
  select top (1)                                                      
   a.row_id as Code, a.lr_id as Text,  
   STUFF((
    SELECT ', ' + 
           ISNULL(CAST(ch.row_id AS NVARCHAR), '') + '|' + 
           ISNULL(ch.title, '') + '|' + 
           ISNULL(CAST(lc.amount AS NVARCHAR), '')
    FROM tbl_lr_charges lc
    INNER JOIN tbl_chrg_head ch ON lc.lr_chrg_hd2chrg_hd = ch.row_id
    WHERE lc.lr_chrg_item2lr_head = a.row_id
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ChargesDetails
,
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                
   b.elm_ref as LrStatus,                               
   a.lr_ops_status2app_elm as LrStatusID,                               
   d.branch_name as LrToBranch,                                 
   e.cust_name as LrConsignee, f.cust_name as LrConsinor,                                                      
   a.invoice_value as LrInvoiceValue, a.grand_total as LrAmount,                                                       
   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                                                      
   '0' as LrDeliveryArea,                                                      
   a.lr_payment_type2app_elm as LrPaymentType_Code,                                                       
     (select name from tbl_app_list_elm  with(nolock)  where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                                      
   (select name from tbl_app_list_elm with(nolock)  where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,                                                      
      (select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrActualWeight,                                  
   (select sum(item_qty) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrOrginalQuantity,                                  
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = a.row_id) as LrChargedWeight,                                                        
  --f.row_id,                                 
  --a.grand_total as 'BookingAmount',                                     
 (select isnull(sum(amount),0) as 'BookingAmount' from TBL_LR_CHARGES  with(nolock) where lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)                 
  and lr_chrg_item2lr_head =a.row_id  and (lr_chrg_challan2challen IS NULL or lr_chrg_challan2challen =0)--and lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm
  ) as 'BookingAmount' ,                                     
                                 
  0 as AdditionalCharges,0 as CSAmount,a.grand_total as RecievedAmount,'' as Receiver,0 as ToBranchStateID,0 as FromBranchStateID,                                      
  0 as BillingPartyStateID,j.branch_name as LrFromBranch,cast(0 as float) as Deduction,cast(0 as float) as TDS                         
   from tbl_lr_head a  with(nolock) 
  join tbl_app_list_elm b   with(nolock) on a.lr_ops_status2app_elm = b.row_id
  left join  tbl_app_list_elm c  with(nolock) on a.lr_payable2app_elm = c.row_id  
  left join tbl_branch d  with(nolock) on a.lr_to2branch = d.row_id  
 join tbl_bus_cust e  with(nolock) on a.lr_con2bc_cust = e.row_id
 join  tbl_bus_cust f  with(nolock) on a.lr_cor2bc_cust = f.row_id 
 left join TBL_BRANCH j  with(nolock) on a.lr_frm2branch = j.row_id
  left join tbl_branch CB  with(nolock) on a.lr_current_br2site=CB.row_id       
  where 
   a.row_id=@nLrRowId              
              
                   
                    
              
                  
                  
goto Normal_Exit;                          
                          
Custom_Error_Exit:                          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                          
                          
Normal_Exit:                          
                          
end try                              
begin catch                               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                          
end catch; 