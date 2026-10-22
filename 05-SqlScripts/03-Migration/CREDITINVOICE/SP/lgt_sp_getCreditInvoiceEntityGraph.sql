          
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getCreditInvoiceEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getCreditInvoiceEntityGraph;
end

go       
              
   -- [lgt_sp_getCreditInvoiceEntityGraph] 500116381     
                                 
CREATE procedure [dbo].[lgt_sp_getCreditInvoiceEntityGraph](                                          
 @nEntityRowId int                                          
)                                           
as                                          
begin                                          
 select                                            
  top 1 row_id,challen_id,create_dt,chal_for2bus_cust as Customer_Code, issez, remark, 
   a.assigne2contact as AssignePerson_Code,
   a.party2adress as PartyAdress_Code,
  (select line1 from TBL_ADDRESS  ale where ale.row_id=party2adress) as PartyAdress_Text,

   a.part2state as PartyState_Code,
  (select state_name from tbl_state  ale where ale.row_id=part2state) as PartyState_Text,
  a.partygstno,a.attachment_id,a.uploading_count,
    a.invoicetype2applist as Invoicetype_Code,
  (select name from tbl_app_list_elm  ale where ale.row_id=invoicetype2applist) as Invoicetype_Text,

   isnull(( select cntc.fname + ' ' + cntc.lname from TBL_CONTACT cntc where cntc.row_id= a.assigne2contact) ,'')as AssignePerson_Text,
  --(select cust_name + ' ('+isnull(note,'')+ + ')' from TBL_BUS_CUST where row_id=a.chal_for2bus_cust) as Customer_Text,   
  (select cust_name  from TBL_BUS_CUST where row_id=a.chal_for2bus_cust) as Customer_Text,   
  (select Bill_Report_Name from TBL_BUS_CUST where row_id=chal_for2bus_cust) as PrintPath,
  transport_mode2app_elm as TransportMode_Code,
  (select name from TBL_APP_LIST_ELM  ale where ale.row_id=transport_mode2app_elm) as TransportMode_Text,
  roundup,
   total_amount,CGST,SGST,IGST,UGST,Discount,grand_Total,                                        
  a.chal_createdby2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where a.chal_createdby2branch = row_id) as CreatedByBranch_Text,                                         
    a.chal_createdfor2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where a.chal_createdfor2bus_acc = row_id) as CreatedForAccount_Text,                                        
   a.chal_createdfor2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where a.chal_createdfor2bus_dept = row_id) as CreatedByDept_Text,                                         
    a.chal_createdby2user as CreatedByUser_Code,(select login_id from tbl_user where a.chal_createdby2user = row_id) as CreatedByUser_Text,a.CGST,a.SGST,a.IGST,a.UGST,                              
 a.chal_type2app_elm as CashType_Code,(select name from TBL_APP_LIST_ELM where row_id=a.chal_type2app_elm) as CashType_Text ,                            
 ISNULL(a.isFinal,0) as isFinal ,a.IRNNo as IRNNo,a.chal_for2billingState as BillingState_Code, (select  state_name from TBL_STATE where a.chal_for2billingState = row_id) as BillingState_Text,    
 0 as isAdmin,ISNULL(a.chal_status,0) as ChalStatus, isnull(a.isSubmitted,0) as isSubmitted                 
 from TBL_CHALLEN_HEAD_SALES a                                          
 where row_id = @nEntityRowId;                                          
                                         
 /*                                           
  Please note cannot select (actual) gdm details row id as it is getting lost due to summarization. What row id goes to POCO object                                           
  load into C# as gdm details is dummay row_num(). During save add do not need this.  Delete gdm details will work using LR row id.                                          
 */                                          
select a.row_id,a.chal_for2chal_head,a.chal_for2challr_head,cast(l.creation_dt as varchar(10)) as LrDate,  
STUFF((
    SELECT ', ' + 
           ISNULL(CAST(ch.row_id AS NVARCHAR), '') + '|' + 
           ISNULL(ch.title, '') + '|' + 
           ISNULL(CAST(lc.amount AS NVARCHAR), '')
    FROM tbl_lr_charges lc
    INNER JOIN tbl_chrg_head ch ON lc.lr_chrg_hd2chrg_hd = ch.row_id
    WHERE lc.lr_chrg_item2lr_head = l.row_id
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 2, '') AS ChargesDetails,
--(select cust_name + ' ('+isnull(note,'')+ + ')' from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignor,                                        
--(select cust_name + ' ('+isnull(note,'')+ + ')' from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignee,     
(select cust_name + ' ('+isnull(note,'')+ + ')' from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                        
(select cust_name + ' ('+isnull(note,'')+ + ')' from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,
 l.lr_payment_type2app_elm as LrPaymentType_Code, l.row_id as LrRowId, l.lr_id as LrText,                                       
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                                        
BookingAmount,AdditionalCharges,CSAmount,a.grand_Total,Discount,ISNULL(a.CGST,0) as CGST,ISNULL(a.SGST,0) as SGST,ISNULL(a.IGST,0) as IGST, ISNULL(a.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm,              
e.branch_name as LrFromBranch,d.branch_name as LrToBranch ,  l.lr_total_qty as LrQuantity, l.lr_total_weight as LrWeight             
from TBL_CHALLEN_DETAILS_SALES a                                         
inner join tbl_lr_head l on a.chal_for2challr_head=l.row_id                 
left join tbl_branch d on l.lr_to2branch=d.row_id              
inner join tbl_branch e on l.lr_frm2branch=e.row_id           
where chal_for2chal_head=@nEntityRowId                     
              
                                        
                                        
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head,is_allow  from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@nEntityRowId                                        
                                        
                              
  
  select
  row_id ,receipt_attachment2receipt_head ,
  receipt_attachment2receipt_head,img_name,attachmentid,img_extension,linked_dt
  from TBL_CHALLEN_ATTACHMENT 
  where receipt_attachment2receipt_head=@nEntityRowId                                        

end; 