if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectChallenHeadLRForSettlement') and type = 'P')
begin
   drop procedure lgt_sp_SelectChallenHeadLRForSettlement;
end

go


 -- exec lgt_sp_SelectChallenHeadLRForSettlement  '6600005213',536872878                   
CREATE  PROCEDURE [dbo].[lgt_sp_SelectChallenHeadLRForSettlement] (                        
 @sChallenID varchar(30),                        
 @sLoginBranchRowId int                 
              
)                        
as                            
begin try
 declare @LGT_IS_PARTIAL_CS int=0;
 select @LGT_IS_PARTIAL_CS=ISNULL(TRY_CONVERT(int,def_value),0)
 from dbo.TBL_APP_CONFIG_VAR where var_name='LGT_IS_PARTIAL_CS';                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
    declare @Paymentstatus int;                
                
 select top 1 @Paymentstatus=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='CREDIT'                
 select                        
  CH.row_id as Code,CH.challen_id+'|'+ LH.lr_id as Text,CH.receiptmode2AppElm as ModeOfPayment_Code,                   
     (select top 1 Name from TBL_APP_LIST_ELM with(nolock) where row_id=CH.receiptmode2AppElm) as ModeOfPayment_Text                  
  ,CH.challen_id as InvoiceNo,LH.row_id as LRRowID                  
  ,ISNULL(CH.transaction_id,'') as transaction_id,CH.transaction_date,                    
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
  isnull((select cust_name from TBL_BUS_CUST  bc  with(nolock)  where LH.lr_con2bc_cust = bc.row_id),'') as Consignee,    
  isnull((select route_name from TBL_BUS_CUST  bc with(nolock)  where LH.lr_con2bc_cust = bc.row_id),'') as Consignee_Route,    
    
   (select elm_ref from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,    
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType,
   CONVERT(float,dbo.lgt_fn_challan_lr_pending_amount(CH.row_id,LH.row_id,NULL)) as total_pending_amount,
   ISNULL(CH.latest_settlement_no,'') as LatestSettlementNo    
 from  TBL_CHALLEN_HEAD_SALES CH with(nolock) inner join TBL_CHALLEN_DETAILS_SALES CHD with(nolock) on CHD.chal_for2chal_head=CH.row_id                     
  inner join tbl_lr_head LH with(nolock)  on LH.row_id=CHD.chal_for2challr_head   
  left join TBL_BUS_CUST bc on bc.row_id=LH.lr_con2bc_cust
 left outer join TBL_LEDGERS L on L.row_id=CH.bank2Ledger                      
 where                     
 CH.receiptmode2AppElm =@Paymentstatus                    
 and           
 CH.challen_id =  @sChallenID
 and (@LGT_IS_PARTIAL_CS=0 OR
      ((not exists
          (select 1 from dbo.TBL_SETTLEMENT_DETAIL psd
           join dbo.TBL_SETTLEMENT_HEAD psh on psh.row_id=psd.set_for2st_head
           where psd.challen2challen_head=CH.row_id
             and psd.lr2lr_head=LH.row_id
             and psh.row_id>ISNULL((select top 1 TRY_CONVERT(int,def_value)
                                    from dbo.TBL_APP_CONFIG_VAR
                                    where var_name='LGT_PARTIAL_CS_BASE_SETTLEMENT_ROWID'),0)
             and isnull(psh.isFinal,0)=1 and isnull(psd.is_cancel,0)=0
             and isnull(psd.payment_status2app_elm,0)<>ISNULL(@Paymentstatus,-1))
        or dbo.lgt_fn_challan_lr_pending_amount(CH.row_id,LH.row_id,NULL)>0)
       and not exists
           (select 1 from dbo.TBL_SETTLEMENT_DETAIL rsd
            join dbo.TBL_SETTLEMENT_HEAD rsh on rsh.row_id=rsd.set_for2st_head
            where rsd.challen2challen_head=CH.row_id
              and isnull(rsh.isFinal,0)=0 and isnull(rsd.is_cancel,0)=0)))                    
                 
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
GO


