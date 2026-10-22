if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getSettlementEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getSettlementEntityGraph;
end

go

--lgt_sp_getSettlementEntityGraph 500029391  
    
-- lgt_sp_getSettlementEntityGraph 846434987        
--lgt_sp_getSettlementEntityGraph 846434961      
        --lgt_sp_getSettlementEntityGraph 846434961    
      
--lgt_sp_getSettlementEntityGraph 268623676          

--lgt_sp_getSettlementEntityGraph 500000659  
    
-- lgt_sp_getSettlementEntityGraph 846434987        
--lgt_sp_getSettlementEntityGraph 846434961      
        --lgt_sp_getSettlementEntityGraph 846434961    
      
--lgt_sp_getSettlementEntityGraph 268623676          
CREATE  PROCEDURE [dbo].[lgt_sp_getSettlementEntityGraph](                        
 @nEntityRowId int                        
)          
as           
begin     
declare @credittype int;
select @credittype=dbo.rwf_fn_getAppListElmRowId( 'BILL_RECEIPT_TYPES','CREDIT')   
select row_id,settlement_no,create_dt,financialyer2finyear,entry_date,settlement_by,remark,          
_f_row_id,_f_obj_id,isFinal,transaction_id,          
transaction_date,set_for2bus_cust,          
set_for2bus_cust as Customer_Code,   
rto2vehmaster as RtoNo_Code,
(select rto_no from TBL_VEHICLE_MASTER where row_id=rto2vehmaster ) as RtoNo_Text,
supervisor2buscust as Suppervisor_Code,
(select fname +  lname from TBL_CONTACT where row_id=supervisor2buscust ) as Suppervisor_Text,

assignee_person2user as AssigneePerson_Code,
(select  fname + ' ' + lname from tbl_contact where row_id=assignee_person2user )as AssigneePerson_Text,

  (select cust_name from TBL_BUS_CUST where row_id=set_for2bus_cust) as Customer_Text,          
  payment_status2app_elm as ModeOfPayment_Code,                      
  (select name from tbl_app_list_elm where payment_status2app_elm = row_id) as ModeOfPayment_Text,                       
  bank2ledger as Bank_Code,                      
  (select sub_name from tbl_ledgers where row_id=bank2ledger) as Bank_Text,          
            
    set_createdby2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where set_createdby2branch = row_id) as CreatedByBranch_Text,                       
    set_createdfor2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where set_createdfor2bus_acc = row_id) as CreatedForAccount_Text,                      
   set_createdfor2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where set_createdfor2bus_dept = row_id) as CreatedByDept_Text,           
   set_createdby2user as CreatedByUser_Code,(select login_id from tbl_user where set_createdby2user = row_id) as CreatedByUser_Text          
             
,set_for2ts_head as Temposheet_Code,                      
  (select temposheet_no from TBL_TEMPOSHEET_HEAD where row_id=set_for2ts_head) as Temposheet_Text    
  
from TBL_Settlement_Head where row_id=@nEntityRowId          
          
--select a.row_id,set_for2st_head,challen2challen_head,lr2lr_head,          
--ops_status2app_elm as ops_status2app_elm_Code,          
-- (select name from tbl_app_list_elm where ops_status2app_elm = row_id) as ops_status2app_elm_Text,                       
--payment_status2app_elm as ModeOfPayment_Code,                      
--  (select name from tbl_app_list_elm where payment_status2app_elm = row_id) as ModeOfPayment_Text,                       
--transaction_id,cast(transaction_date as datetime) as transaction_date,          
-- bank2ledger as Bank_Code,                      
--  (select sub_name from tbl_ledgers where row_id=bank2ledger) as Bank_Text,          
--  Total_Received_Amount,          
--createdate,TDS,Deduction,CGST,SGST,IGST,CSAMOUNT,set_for2ts_head, additionalcharge,         
--CSAMOUNT+IGST+SGST+CGST +additionalcharge  as TotalAmount,          
--(select top 1 challen_id from TBL_CHALLEN_HEAD_SALES where row_id=challen2challen_head) as InvoiceNo,          
--(select top 1 lr_id from TBL_LR_HEAD where row_id=lr2lr_head) as LRId,          
--(select top 1 reason from TBL_REASON_MASTER where row_id=DeductionReason) as DeductionReason_Text,          
--DeductionReason as DeductionReason_Code,  
--(select cust_name from TBL_BUS_CUST  with(nolock)  where LH.lr_con2bc_cust = row_id) as Consignee, 
--(select sum(isnull(item_act_wt,0)) from tbl_lr_details where lr_details2lr_head =  a.lr2lr_head) as LrTotalWeight,
--(select name from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,  
--   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType,  

   		
		     
--		a.hamali_amount, a.ddr_amount, a.chrg_dtls_row_id,
--		lh.lr_total_qty as LrQuantity

--	,CASE 
--    WHEN (a.payment_status2app_elm = @credittype --and sh.isFinal=1
--	)
--    THEN 1 
--    ELSE 0 
--END AS IsDisableTemposheetForCredit
--from TBL_settlement_detail a 
--left join tbl_lr_head lh on a.lr2lr_head = lh.row_id
----left join TBL_Settlement_Head sh on sh.row_id=@nEntityRowId
--where set_for2st_head=@nEntityRowId     

SELECT 
    a.row_id,
    a.set_for2st_head,
    a.challen2challen_head,
    a.lr2lr_head,          
    a.ops_status2app_elm AS ops_status2app_elm_Code,          
    (SELECT name FROM tbl_app_list_elm WHERE row_id = a.ops_status2app_elm) AS ops_status2app_elm_Text,                       
    a.payment_status2app_elm AS ModeOfPayment_Code,                      
    (SELECT name FROM tbl_app_list_elm WHERE row_id = a.payment_status2app_elm) AS ModeOfPayment_Text,                       
    a.transaction_id,
    CAST(a.transaction_date AS DATETIME) AS transaction_date,          
    a.bank2ledger AS Bank_Code,                      
    (SELECT sub_name FROM tbl_ledgers WHERE row_id = a.bank2ledger) AS Bank_Text,          
    a.Total_Received_Amount,          
    a.createdate,
    a.TDS,
    a.Deduction,
    a.CGST,
    a.SGST,
    a.IGST,
    a.CSAMOUNT,
    a.set_for2ts_head, 
    a.additionalcharge,         
   isnull(a.CSAMOUNT,0)+isnull(a.IGST,0)+isnull(a.SGST,0)+isnull(a.CGST,0) +isnull(a.additionalcharge,0)  as TotalAmount,          
    (SELECT TOP 1 challen_id FROM TBL_CHALLEN_HEAD_SALES WHERE row_id = a.challen2challen_head) AS InvoiceNo,          
    (SELECT TOP 1 lr_id FROM TBL_LR_HEAD WHERE row_id = a.lr2lr_head) AS LRId,          
    (SELECT TOP 1 reason FROM TBL_REASON_MASTER WHERE row_id = a.DeductionReason) AS DeductionReason_Text,          
    a.DeductionReason AS DeductionReason_Code,  
    (SELECT cust_name FROM TBL_BUS_CUST WITH(NOLOCK) WHERE lh.lr_con2bc_cust = row_id) AS Consignee, 
    (SELECT route_name FROM TBL_BUS_CUST WITH(NOLOCK) WHERE lh.lr_con2bc_cust = row_id) AS Consignee_Route, 
    (SELECT SUM(ISNULL(item_act_wt,0)) FROM tbl_lr_details WHERE lr_details2lr_head = a.lr2lr_head) AS LrTotalWeight,
    (SELECT name FROM tbl_app_list_elm WITH(NOLOCK) WHERE lh.lr_payment_type2app_elm = row_id) AS LrPayType,  
    (SELECT name FROM tbl_app_list_elm WITH(NOLOCK) WHERE lh.lr_del_typ2app_elm = row_id) AS LrDeliveryType,  
    a.hamali_amount,
    a.ddr_amount,
	a.is_rec,a.is_final,
	a.rec_branch2branch as RecBranch_Code,
	(select branch_name from tbl_branch where row_id=a.rec_branch2branch) as RecBranch_Text,
	CONVERT(float, COALESCE(
		a.total_pending_amount,
		dbo.lgt_fn_challan_lr_pending_amount(
			a.challen2challen_head,
			a.lr2lr_head,
			@nEntityRowId))) AS total_pending_amount,
	a.rec_date,
	a.rec_user2user as RecUser_Code,
	(select login_id from tbl_user where row_id=a.rec_user2user) as RecUser_Text,
	a.remark,
    a.chrg_dtls_row_id,
    lh.lr_total_qty AS LrQuantity,
	a.ReturnReason as ReturnReason_Code,
	isnull((select name from TBL_APP_LIST_ELM ale where ale.row_id=a.ReturnReason),'') as ReturnReason_Text,
    CASE 
        WHEN a.payment_status2app_elm = @credittype
             AND sh.isFinal = 1
        THEN 1 
        ELSE 0 
    END AS IsDisableTemposheetForCredit
FROM TBL_settlement_detail a 
LEFT JOIN tbl_lr_head lh ON a.lr2lr_head = lh.row_id
LEFT JOIN TBL_Settlement_Head sh ON a.set_for2st_head = sh.row_id
WHERE a.set_for2st_head = @nEntityRowId;

end          
          GO




