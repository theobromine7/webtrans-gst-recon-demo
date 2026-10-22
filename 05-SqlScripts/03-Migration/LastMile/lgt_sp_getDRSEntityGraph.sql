if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDRSEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getDRSEntityGraph;
end

go

--lgt_sp_getDRSEntityGraph 500016519                
--lgt_sp_getDRSEntityGraph 1122334514                  
CREATE proc [dbo].[lgt_sp_getDRSEntityGraph]                      
(@DRSID int)                      
as                      
begin                      
                      
--select top 1 row_id as RowId,temposheet_no as DRSNo,drivername as drivername,createdatetime as EntryDate,tdate,ttime,remarks as Remark,contactno as DriverNumber,                      
--vendor2bus_Cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=vendor2bus_Cust) as VehicleVendor_Text,                      
--ts_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master with(nolock) where row_id=ts_vehicle2vehicle) as VehicleRtoNo_Text,                      
--ts_from2branch as CreatedByBranch_Code ,(select branch_name from tbl_branch with(nolock) where ts_from2branch = row_id) as CreatedByBranch_Text,                      
--ts_status2app_elm as DRSStatus_Code,(select name from TBL_APP_LIST_ELM with(nolock) where row_id=ts_status2app_elm) DRSStatus_Text,                      
--temposheet_superviser2contact as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=temposheet_superviser2contact) as Supervisor_Text,                      
--temposheet_loader2contact as Loader_Code,(select salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id=temposheet_loader2contact) as Loader_Text                      
                      
--from TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSID                      
                      
select top 1 row_id ,temposheet_no ,drivername ,createdatetime ,tdate,ttime,remarks ,contactno ,                      
vendor2bus_Cust as VehicleVendor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=vendor2bus_Cust) as VehicleVendor_Text,   
 
    CASE 
        WHEN EXISTS (
            SELECT 1 
            FROM TBL_BILL_RECEIPTS WITH (NOLOCK)
            WHERE _f_row_id = @DRSID 
              AND _f_obj_id = 269
        ) 
        THEN 1 
        ELSE 0 
    END AS IsDisable,
	route2localroute as LocalRouteName_Code,
	(select local_route_name from TBL_LOCAL_ROUTE where row_id=route2localroute) as LocalRouteName_Text,

ts_vehicle2vehicle as VehicleRtoNo_Code,(select rto_no from tbl_vehicle_master with(nolock) where row_id=ts_vehicle2vehicle) as VehicleRtoNo_Text,                      
ts_from2branch as CreatedByBranch_Code ,(select branch_name from tbl_branch with(nolock) where ts_from2branch = row_id) as CreatedByBranch_Text,                      
ts_status2app_elm as DRSStatus_Code,(select name from TBL_APP_LIST_ELM with(nolock) where row_id=ts_status2app_elm) DRSStatus_Text,                      
temposheet_superviser2contact as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=temposheet_superviser2contact) as Supervisor_Text,                      
temposheet_loader2contact as Loader_Code,(select salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id=temposheet_loader2contact) as Loader_Text                      
,isnull(ConsolidateEwayBills,'') as ConsolidateEwayBills
,temofrom2area as FromLocation_Code,                                
   isnull((select name from tbl_area fm with(nolock) where fm.row_id = temofrom2area),'') as FromLocation_Text,                                
 tempoto2area as ToLocation_Code,                                
   isnull((select name from tbl_area  ta with(nolock) where ta.row_id = tempoto2area),'')  as ToLocation_Text,
   Scanned_Total_QTY
from TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSID                      
                      
                      
--select row_id,ts_det2ts_head,ts_det2lr_head,linked_dt,walkin_partyname,ts_challen2challen_head,                      
--LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
--(select name from TBL_APP_LIST_ELM with(nolock) where row_id=LR_OPS_STATUS2APP_ELM) DocumentStatus_Text                      
--from TBL_TEMPOSHEET_DET with(nolock) where ts_det2ts_head=@DRSID                  
                  
select a.row_id,a.ts_det2ts_head,a.ts_det2lr_head,a.linked_dt,a.walkin_partyname,a.ts_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
(select route_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee_Route,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
CDS.BookingAmount as BookingAmount,CDS.AdditionalCharges,CDS.CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
ISNULL(CDS.last_lr_ops_status2app_elm,0) as last_lr_ops_status2app_elm,l.lr_id as LrText ,
a.Scanned_QTY
                 
from TBL_TEMPOSHEET_DET a with(nolock)                  
inner join TBL_TEMPOSHEET_HEAD TH on TH.row_id= a.ts_det2ts_head              
inner join tbl_lr_head l  with(nolock) on a.ts_det2lr_head=l.row_id                   
--inner join TBL_CHALLEN_HEAD_SALES CHS on CHS._f_row_id=a.ts_det2ts_head                  
--and CHS._f_obj_id=269                  
inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2challr_head=a.ts_det2lr_head              
--inner join TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2chal_head=CHS.row_id              
inner join TBL_CHALLEN_HEAD_SALES CHS on CHS.row_id=CDS.chal_for2chal_head               
and CHS._f_row_id= @DRSID                 
and CHS._f_obj_id=269              
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.ts_det2ts_head=@DRSID                  
union            
select a.row_id,a.ts_det2ts_head,a.ts_det2lr_head,a.linked_dt,a.walkin_partyname,a.ts_challen2challen_head,                      
a.LR_OPS_STATUS2APP_ELM as DocumentStatus_Code,                      
(select name from TBL_APP_LIST_ELM with(nolock) where row_id=a.LR_OPS_STATUS2APP_ELM) DocumentStatus_Text,                  
cast(l.creation_dt as varchar(10)) as LrDate,                  
(select cust_name from tbl_bus_cust where l.lr_cor2bc_cust=row_id) as LrConsignor,                                
(select cust_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee,                                
(select route_name from tbl_bus_cust where l.lr_con2bc_cust=row_id) as LrConsignee_Route,                                
 l.lr_payment_type2app_elm as LrPaymentType_Code,                  
(select name from tbl_app_list_elm where l.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,                   
0 as BookingAmount,0 as AdditionalCharges,0 as CSAmount,                  
a.walkin_partyname as Receiver,                  
FB.branch_name as LrFromBranch, TB.branch_name as LrToBranch,                  
 l.lr_total_qty as LrQuantity,                  
(select sum(item_act_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrActualWeight,                   
   (select sum(item_charged_wt) from tbl_lr_details with(nolock)  where lr_details2lr_head = l.row_id) as LrChargedWeight,                  
0 as last_lr_ops_status2app_elm,l.lr_id as LrText,a.Scanned_QTY                       
from TBL_TEMPOSHEET_DET a with(nolock)                  
inner join TBL_TEMPOSHEET_HEAD TH on TH.row_id= a.ts_det2ts_head              
inner join tbl_lr_head l  with(nolock) on a.ts_det2lr_head=l.row_id                   
inner join TBL_BRANCH FB on l.lr_frm2branch=FB.row_id                  
inner join TBL_BRANCH TB on l.lr_to2branch=TB.row_id                  
where a.ts_det2ts_head=@DRSID            
and not exists(select top 1 * from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=a.ts_challen2challen_head)            
                      
                       
select row_id ,chal_for2chal_head ,chal_chrg_bp2app_elm ,charges_amount,chal_charges2charg_head ,chal_for2challr_head,_f_row_id           
from TBL_CHALLEN_CHARGES_SALES with(nolock) where Exists (select row_id from TBL_CHALLEN_HEAD_SALES with(nolock)           
where _f_row_id=@DRSID and _f_obj_id='269' and TBL_CHALLEN_CHARGES_SALES.chal_for2chal_head=TBL_CHALLEN_HEAD_SALES.row_id)           
order by chal_for2challr_head asc                     
                      
select row_id,amount,ts_purchase_chrg2ts_head,ts_purchase_chrg2chrg_head from TBL_TS_PURCHASE_CHARGES with(nolock)           
where ts_purchase_chrg2ts_head=@DRSID                      

select
    dr.row_id,
    dr.drs_route2ts_head,
    dr.drs_route2localroute as LocalRouteName_Code,
    isnull(lr.local_route_name, '') as LocalRouteName_Text
from tbl_drs_route dr with(nolock)
left join TBL_LOCAL_ROUTE lr with(nolock) on lr.row_id = dr.drs_route2localroute
where dr.drs_route2ts_head = @DRSID
order by dr.row_id
                      
End     
