  ---     USP_GetVDetail    273468682     
alter PROCEDURE [dbo].[USP_GetVDetail]             
 @voucherdetail2vmaster varchar(20)          
AS              
SELECT  TBL_VOUCHER_DETAIL.row_id, dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers,                
dbo.TBL_VOUCHER_DETAIL.vch_amt_type2app_elm, dbo.TBL_LEDGERS.sub_name,               
dbo.TBL_APP_LIST_ELM.name, dbo.TBL_LEDGERS.row_id AS LedgerID,                
dbo.TBL_VOUCHER_DETAIL.amount,dbo.TBL_VOUCHER_DETAIL.actual_amount,dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster,                
dbo.TBL_VOUCHER_DETAIL.row_id AS VdtlRow_Id,dbo.TBL_LEDGERS.billwisebalance,               
dbo.TBL_LEDGERS.cost_center_appl, dbo.TBL_VOUCHER_DETAIL.narration            
,  RoW_Number()Over(order by dbo.TBL_VOUCHER_DETAIL.row_id)  as Row_num          
       
FROM         dbo.TBL_VOUCHER_DETAIL with (nolock) left JOIN              
dbo.TBL_LEDGERS with (nolock) ON  dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers =dbo.TBL_LEDGERS.row_id           
left JOIN dbo.TBL_APP_LIST_ELM with (nolock) ON dbo.TBL_VOUCHER_DETAIL.vch_amt_type2app_elm = dbo.TBL_APP_LIST_ELM.row_id           
WHERE   TBL_VOUCHER_DETAIL.voucherdetail2vmaster=@voucherdetail2vmaster 