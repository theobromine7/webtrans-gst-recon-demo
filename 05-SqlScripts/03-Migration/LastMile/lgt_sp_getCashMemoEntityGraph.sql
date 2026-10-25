if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCashMemoEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getCashMemoEntityGraph;
end

go
                
 -- [lgt_sp_getCashMemoEntityGraph] 2002                 
CREATE procedure [dbo].[lgt_sp_getCashMemoEntityGraph](                        
 @nEntityRowId int                        
)                         
as                        
begin                        
 select                          
  top 1 row_id,challen_id,_f_row_id,create_dt,chal_for2bus_cust as Customer_Code,                      
  (select cust_name from TBL_BUS_CUST where row_id=a.chal_for2bus_cust) as Customer_Text,                      
  receiptmode2AppElm as ModeOfPayment_Code,                      
  (select name from tbl_app_list_elm where a.receiptmode2AppElm = row_id) as ModeOfPayment_Text,                       
  a.bank2ledger as Bank_Code,                      
  (select sub_name from tbl_ledgers where row_id=a.bank2ledger) as Bank_Text,                      
isnull(transaction_id,trans_no) as transaction_id,  transaction_date,chal_note,total_amount,CGST,SGST,IGST,UGST,TDS,Deduction,Total_Received_Amount,                      
  a.chal_createdby2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.chal_createdby2branch = row_id) as CreatedByBranch_Text,                       
    a.chal_createdfor2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.chal_createdfor2bus_acc = row_id) as CreatedForAccount_Text,                      
   a.chal_createdfor2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.chal_createdfor2bus_dept = row_id) as CreatedByDept_Text,                       
    a.chal_createdby2user as CreatedByUser_Code,(select login_id from tbl_user where a.chal_createdby2user = row_id) as CreatedByUser_Text,a.CGST,a.SGST,a.IGST,a.UGST,            
 a.chal_type2app_elm as CashType_Code,(select name from TBL_APP_LIST_ELM where row_id=a.chal_type2app_elm) as CashType_Text ,          
 ISNULL(isFinal,0) as isFinal,webimg  ,_f_obj_id ,attachment_id
 ,
 CASE 
        WHEN (SELECT def_value FROM TBL_APP_CONFIG_VAR where var_name='LGT_IS_PHONEPAY_INTEGRATION') = '1' THEN 1
        ELSE 0
    END AS IsApplyPhonepayintergration
 from TBL_CHALLEN_HEAD_SALES a                        
 where row_id = @nEntityRowId;                        
                         
 /*                         
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object                         
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.                        
 */                        
select a.row_id,a.chal_for2chal_head,a.chal_for2challr_head,cast(l.creation_dt as varchar(10)) as LrDate,                      
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                      
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                      
 l.lr_payment_type2app_elm as LrPaymentType_Code, l.lr_id as LrText,                     
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                      
BookingAmount,AdditionalCharges,CSAmount as CSAmount,RecievedAmount,TDS,Deduction,Receiver,ISNULL(a.CGST,0) as CGST,ISNULL(a.SGST,0) as SGST,ISNULL(a.IGST,0) as IGST, ISNULL(a.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm                     
from TBL_CHALLEN_DETAILS_SALES a                       
inner join tbl_lr_head l on a.chal_for2challr_head=l.row_id                      
where chal_for2chal_head=@nEntityRowId                      
                      
                      
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head ,chal_for2challr_charges
 from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@nEntityRowId                      
                      
                      
                      
end;   


