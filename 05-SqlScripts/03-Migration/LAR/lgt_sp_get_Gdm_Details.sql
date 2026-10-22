if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_get_Gdm_Details') and type = 'P')
begin
   drop procedure lgt_sp_get_Gdm_Details;
end

--	select * from TBL_gdm_HEAD where gdm_id ='18CN00002535'
go
--lgt_sp_get_Gdm_Details 500012275        
CREATE proc lgt_sp_get_Gdm_Details        
@GDM_ROW_ID int        
as        
begin        
select GD.row_id as GDMDt_rowId,LH.lr_id,LD.row_id as LD_rowId,GD.lr_itm_qty as item_qty,LD.item_act_wt,ld.item_charged_wt,LD.invoice_no,LD.lr_pkg_type2app_elm as PackageType_Code,b.name as PackageType_Text ,        
LD.lr_items2app_elm as Item_Code,a.name as Item_Text ,isnull(GH.reporting_date,getdate()) as reporting_date,
GH.create_date,cast(ISNULL(LH.is_pod_upload,0) as int)   as is_pod_upload   
,ISNULL(bc.cust_name ,'') as consinee
,ISNULL(bc.route_name ,'') as consinee_route
from TBL_GDM_DETAILS GD        
inner join TBL_GDM_HEAD  GH on Gd.gdm_det2gdm_head=GH.row_id    
inner join TBL_LR_HEAD LH on Gd.lr_dispatched2lr_head=LH.row_id        
inner join TBL_LR_DETAILS LD on LH.row_id=LD.lr_details2lr_head and GD.gdm_ref2lr_details=LD.row_id       
left join TBL_APP_LIST_ELM a on a.row_id=Ld.lr_items2app_elm        
left join TBL_APP_LIST_ELM b on b.row_id=Ld.lr_pkg_type2app_elm        
left join tbl_bus_cust bc on bc.row_id=LH.lr_con2bc_cust        
where gdm_det2gdm_head=@GDM_ROW_ID        
end 


