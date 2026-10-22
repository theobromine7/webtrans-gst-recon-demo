if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChallenHeadLRForSettlement') and type = 'P')
begin
   drop procedure lgt_sp_SelectChallenHeadLRForSettlement;
end

go


 -- exec lgt_sp_SelectChallenHeadLRForSettlement  'CS04060628',268436477                   
CREATE procedure [dbo].[lgt_sp_SelectChallenHeadLRForSettlement] (                        
 @sChallenID varchar(30),                        
 @sLoginBranchRowId int                 
              
)                        
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
    declare @Paymentstatus int;                
                
 select top 1 @Paymentstatus=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='CREDIT'                
 select                        
  CH.row_id as Code,CH.challen_id+'|'+ LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                   
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                  
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                  
  ,COALESCE(isnull(CH.transaction_id,0),0) as transaction_id,CH.transaction_date,                    
  isnull(CHD.CSAmount,0) +isnull(CHD.CGST,0)+ISNULL(CHD.IGST,0)+isnull(CHD.SGST,0) as total_amount,(isnull(CHD.CSAmount,0) +isnull(CHD.CGST,0)+ISNULL(CHD.IGST,0)+isnull(CHD.SGST,0))-(isnull(CHD.TDS,0)+isnull(CHD.Deduction,0)) as Total_Received_Amount,CHD.
  
    
      
        
          
TDS,CHD.Deduction,'' as DeductionReason,                      
  isnull(L.sub_name,'') as BankName_Text,                    
  case                    
  when   l.row_id=null then -1                    
  when    l.row_id=0 then -1                    
  when   l.row_id > 0 then   l.row_id                    
  end  as BankName_Code,isnull(CHD.CGST,0) as CGST,ISNULL(CHD.IGST,0) as IGST,isnull(CHD.SGST,0) as SGST,              
  isnull(CHD.CSAmount,0) as WithoutGSTtotal_amount  ,          
  LH.lr_total_qty as LrQuantity,    
  isnull((select sum(isnull(item_act_wt,0)) from tbl_lr_details where lr_details2lr_head = LH.row_id),0) as LrTotalWeight,    
  (select cust_name from TBL_BUS_CUST  with(nolock)  where LH.lr_con2bc_cust = row_id) as Consignee,    
    
   (select elm_ref from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,    
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType    
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock) inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                     
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head                    
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger                      
 where                     
 CH.receiptmode2AppElm =@Paymentstatus                    
 and           
 CH.challen_id =  @sChallenID                    
                 
 order by  CH.row_id                    
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch; 

go
