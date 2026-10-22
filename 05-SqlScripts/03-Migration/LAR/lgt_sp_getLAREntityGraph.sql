if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLAREntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getLAREntityGraph;
end

go

    --    lgt_sp_getLAREntityGraph  500022019
      
                
CREATE procedure [dbo].[lgt_sp_getLAREntityGraph](                      
 @LARID int                      
)        
as         
begin        
declare @nEntityRowId int    
set @nEntityRowId=@LARID    
select row_id,lar_numer,gdm_eta,create_dt,PlannedTransitDays,unloaddate,UnloadingComplete,lar_gdm2gdm as Lar_gdm2gdm_Code,      
 (select gdm_id from TBL_GDM_HEAD where row_id=lar_gdm2gdm) as Lar_gdm2gdm_Text, lar_status2app_elm as lar_status2app_elm_Code,                    
  (select name from TBL_APP_LIST_ELM where row_id=lar_status2app_elm) as lar_status2app_elm_Text,TransitDelay,     
    (select create_date from TBL_GDM_HEAD where row_id=lar_gdm2gdm) as GDMCreate,     
  lar_unloaded2branch as lar_unloaded2branch_Code,                    
  (select branch_name from TBL_BRANCH where lar_unloaded2branch = row_id) as lar_unloaded2branch_Text,                     
        
          
    lar_created2branch as CreatedByBranch_Code,(select branch_name from tbl_branch where lar_created2branch = row_id) as CreatedByBranch_Text,                     
    lar_created2bus_acc as CreatedForAccount_Code,(select name from tbl_bus_acc where lar_created2bus_acc = row_id) as CreatedForAccount_Text,                    
   lar_created2bus_dept as CreatedByDept_Code,(select name from tbl_bus_dept where lar_created2bus_dept = row_id) as CreatedByDept_Text,         
   lar_created2user as CreatedByUser_Code,(select login_id from tbl_user where lar_created2user = row_id) as CreatedByUser_Text,    
   lar_lhs2lhs_head,transit_days,ISNULL(is_edit,0) as is_edit,remarks,    
    lar_unloader2bus_cust as Supervisor_Code,(select cust_name from tbl_bus_cust with(nolock) where row_id=lar_unloader2bus_cust) as Supervisor_Text,    
     lar_unloader2contact as Unloader_Code,  (select salutation + ' ' + fname + ' ' + lname from tbl_contact where row_id=lar_unloader2contact)     as Unloader_Text,    
          lar_godown2branch as lar_godown2branch_Code,(select branch_name from tbl_branch where lar_godown2branch = row_id) as lar_godown2branch_Text,    
          ISNULL(lr_with_error,0) as lr_with_error,ISNULL(PenalityAmt ,0) as PenalityAmt,Scanned_Total_QTY     
from TBL_LAR_HEAD where row_id=@nEntityRowId        
      
select a.row_id,a.qty_disp,a.good_qty_rec,a.bad_qty_rec   ,a.remark, a.isdeliverd,

a.lar_details2gdm_head as lar_details2gdm_head_Code,      
 (select gdm_id from TBL_GDM_HEAD where row_id=a.lar_details2gdm_head) as lar_details2gdm_head_Text,a.lar_details2gdm_details,a.lar_details2lar_head,                     
 a.lar_item_status2app_elm as lar_item_status2app_elm_Code,                    
  ( select status  from CaseStatus with(nolock) where statusID=a.lar_item_status2app_elm ) as lar_item_status2app_elm_Text,     
  a.lar_details_del_type2app_elm as lar_details_del_type2app_elm_Code,                    
  (select name from tbl_app_list_elm where a.lar_details_del_type2app_elm = row_id) as lar_details_del_type2app_elm_Text,upload_path,    
  (select lr_id from TBL_LR_HEAD LRH inner join TBL_GDM_DETAILS GDS on GDS.lr_dispatched2lr_head=LRH.row_id where GDS.row_id=a.lar_details2gdm_details) as LRNO,    
(SELECT 
    
    BC.cust_name 
FROM TBL_GDM_DETAILS GDS
INNER JOIN TBL_LR_HEAD LRH 
    ON GDS.lr_dispatched2lr_head = LRH.row_id
LEFT JOIN TBL_BUS_CUST BC 
    ON BC.row_id = LRH.lr_con2bc_cust
WHERE GDS.row_id = a.lar_details2gdm_details ) as LrConsinee,  
(SELECT 
     BC.route_name 
FROM TBL_GDM_DETAILS GDS
INNER JOIN TBL_LR_HEAD LRH 
    ON GDS.lr_dispatched2lr_head = LRH.row_id
LEFT JOIN TBL_BUS_CUST BC 
    ON BC.row_id = LRH.lr_con2bc_cust
WHERE GDS.row_id = a.lar_details2gdm_details ) as LrConsinee_Route, 
(select  invoice_no from TBL_LR_DETAILS LRD inner join TBL_GDM_DETAILS GDMD on GDMD.gdm_ref2lr_details=LRD.row_id  where GDMD.row_id=a.lar_details2gdm_details) as InvoiceNo,    
        (select  LD.lr_items2app_elm from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id    
where GD.row_id=a.lar_details2gdm_details) as Item_Code,    
    
   (select  c.name from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id inner join TBL_APP_LIST_ELM c on c.row_id=LD.lr_items2app_elm    
where GD.row_id=a.lar_details2gdm_details) as Item_Text,    
    
(select   LD.lr_pkg_type2app_elm from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id    
where GD.row_id=a.lar_details2gdm_details) as PackageType_Code,    
    
   (select  c.name from TBL_GDM_DETAILS GD inner join    
TBL_LR_DETAILS LD on GD.gdm_ref2lr_details=LD.row_id inner join TBL_APP_LIST_ELM c on c.row_id=LD.lr_pkg_type2app_elm    
where GD.row_id=a.lar_details2gdm_details) as PackageType_Text,    
 (select gdm_id from TBL_GDM_HEAD where row_id=a.lar_details2gdm_head) as GDMNO,    
 a.ShortQuantity,ISNULL(a.IsImageUpload,0) as IsImageUpload ,ISNULL(a.IsPodUpload,0) as IsPodUpload ,
 a.Scanned_QTY
    
    
from TBL_LAR_DETAILS a where a.lar_details2lar_head=@nEntityRowId       
    
select a.row_id,a.invoice_no,a.lar_extra2lr_head,a.lar_extra2lar_head,a.extra_damqty,a.extra_qty,a.lar_extra2gdm_head,    
a.lar_extraitem2app_elm as lar_extraitem2app_elm_Code,    
( select name  from TBL_APP_LIST_ELM with(nolock) where row_id=a.lar_extraitem2app_elm )  as lar_extraitem2app_elm_Text,    
a.lar_extrapkgtype2app_elm as lar_extrapkgtype2app_elm_Code,    
(select name from TBL_APP_LIST_ELM where row_id=a.lar_extrapkgtype2app_elm) as lar_extrapkgtype2app_elm_Text,    
a.remarks,a.upload_path,
(select lr_id from TBL_LR_HEAD where row_id=a.lar_extra2lr_head) as LRNO,    
(
    SELECT bc.cust_name
    FROM TBL_LR_HEAD lrh
    INNER JOIN TBL_BUS_CUST bc 
        ON bc.row_id = lrh.lr_con2bc_cust
    WHERE lrh.row_id = a.lar_extra2lr_head
) AS consinee,
(
    SELECT bc.route_name
    FROM TBL_LR_HEAD lrh
    INNER JOIN TBL_BUS_CUST bc 
        ON bc.row_id = lrh.lr_con2bc_cust
    WHERE lrh.row_id = a.lar_extra2lr_head
) AS consinee_route,
(select gdm_id from TBL_GDM_HEAD where row_id=a.lar_extra2gdm_head) as GDMNO,    
a.lar_extraitem_status2app_elm as lar_extraitem_status2app_elm_Code,    
    
  ( select Status  from CaseStatus with(nolock) where StatusId=a.lar_extraitem_status2app_elm ) as lar_extraitem_status2app_elm_Text,ISNULL(a.IsImageUpload,0) as IsImageUpload       
from TBL_LAR_EXTRA_DETAILS a where a.lar_extra2lar_head=@nEntityRowId       
    
    
    
    
end 


