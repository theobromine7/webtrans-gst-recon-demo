if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getFirstmileEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getFirstmileEntityGraph;
end

go
--lgt_sp_getFirstmileEntityGraph 1122334537               
                
CREATE proc [dbo].[lgt_sp_getFirstmileEntityGraph]                      
(@FirstmileID int)                      
as                      
begin                      
                      
                   
select top 1 row_id ,firstmile_no ,drivername ,createdatetime ,fmdate ,fmtime ,remarks ,contactno ,                      
vendor2bus_Cust as VehicleVendor_Code,
(select cust_name from tbl_bus_cust with(nolock) where row_id=vendor2bus_Cust) as VehicleVendor_Text,   
 
    CASE 
        WHEN EXISTS (
            SELECT 1 
            FROM TBL_BILL_RECEIPTS WITH (NOLOCK)
            WHERE _f_row_id = @FirstmileID 
              AND _f_obj_id = 99
        ) 
        THEN 1 
        ELSE 0 
    END AS IsDisable,
fm_vehicle2vehicle as VehicleRtoNo_Code,
(select rto_no from tbl_vehicle_master with(nolock) where row_id=fm_vehicle2vehicle) as VehicleRtoNo_Text,                      
fm_from2branch as CreatedByBranch_Code ,
(select branch_name from tbl_branch with(nolock) where fm_from2branch  = row_id) as CreatedByBranch_Text,                      
fm_status2app_elm as FirstmileStatus_Code,
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=fm_status2app_elm ) FirstmileStatus_Text,                      
fm_superviser2contact as Supervisor_Code,
(select cust_name from tbl_bus_cust with(nolock) where row_id=fm_superviser2contact ) as Supervisor_Text,                      
fm_loader2contact  as Loader_Code,
(select salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id=fm_loader2contact ) as Loader_Text                      
,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills,
fm_from2area  as FromLocation_Code,                                
isnull((select name from tbl_area fm with(nolock) where fm.row_id = fm_from2area ),'') as FromLocation_Text
, is_final
from TBL_FIRSTMILE_HEAD with(nolock) where row_id=@FirstmileID                      
                      
              
select a.row_id,a.fm_det2fm_head,a.fm_det2lr_head,a.linked_dt,a.walkin_partyname,a.fm_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
CDS.BookingAmount as BookingAmount,CDS.AdditionalCharges,CDS.CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
ISNULL(CDS.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm,l.lr_id as LrText ,
ELM.name  as LRBillingStatus
                 
from TBL_FIRSTMILE_DET a with(nolock)                  
inner join TBL_FIRSTMILE_HEAD FH on FH.row_id= a.fm_det2fm_head              
inner join tbl_lr_head l  with(nolock) on a.fm_det2lr_head=l.row_id    
inner join tbl_lr_head LH  with(nolock) on a.fm_det2lr_head=LH.row_id
left join TBL_APP_LIST_ELM ELM with (nolock) on LH.lr_billing_status2app_elm =ELM.row_id
--inner join TBL_CHALLEN_HEAD_SALES CHS on CHS._f_row_id=a.ts_det2ts_head                  
--and CHS._f_obj_id=269                  
inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2challr_head=a.fm_det2lr_head              
--inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2chal_head=CHS.row_id              
inner join TBL_CHALLEN_HEAD_SALES CHS on CHS.row_id=CDS.chal_for2chal_head               
and CHS._f_row_id= @FirstmileID                 
and CHS._f_obj_id=99             
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.fm_det2fm_head=@FirstmileID                  
union            
select a.row_id,a.fm_det2fm_head,a.fm_det2lr_head,a.linked_dt,a.walkin_partyname,a.fm_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
0 as BookingAmount,0 as AdditionalCharges,0 as CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
0 as last_lr_ops_status2app_elm,l.lr_id as LrText,
NULL as LRBillingStatus

from TBL_FIRSTMILE_DET a with(nolock)                  
inner join TBL_FIRSTMILE_HEAD TH on TH.row_id= a.fm_det2fm_head              
inner join tbl_lr_head l  with(nolock) on a.fm_det2lr_head=l.row_id                   
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.fm_det2fm_head=@FirstmileID            
and not exists(select top 1 * from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=a.fm_challen2challen_head)            
                      
                       
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head,_f_row_id           
from tbl_CHALLEN_CHARGES_SALES  -- with(nolock)    where Exists (select row_id from TBL_CHALLEN_HEAD_SALES with(nolock)           
where _f_row_id=@FirstmileID and _f_obj_id='99' 
--and tbl_CHALLEN_CHARGES_SALES.chal_for2chal_head=TBL_CHALLEN_HEAD_SALES.row_id)
           
order by chal_for2challr_head asc                     
                      
select row_id,amount,fm_purchase_chrg2fm_head,fm_purchase_chrg2chrg_head from TBL_FIRSTMILE_CHARGES with(nolock)           
where fm_purchase_chrg2fm_head=@FirstmileID                      
                      
End     