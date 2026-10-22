if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLoadingSheetEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getLoadingSheetEntityGraph;
end

go
--lgt_sp_getLoadingSheetEntityGraph 268437574
create procedure [dbo].lgt_sp_getLoadingSheetEntityGraph(  
   @nEntityRowId int
)     
as  
begin   
  
 select 
 ls.row_id,
 ls.ls_no
 ,ls.ls_create_dt_time
 ,ls.ls_remarks,
 ls.ls_frmbr2branch as LsFromBr2Branch_Code
 ,(select branch_name from tbl_branch frbr where frbr.row_id= ls.ls_frmbr2branch) as LsFromBr2Branch_Text
 , ls.ls_tobranch2branch as ToBranchBr2Br_Code
 ,(select branch_name from tbl_branch tobr where tobr.row_id= ls.ls_tobranch2branch) as ToBranchBr2Br_Text
 ,ls.ls_vehicleno2vehicle as LsVehicleNo2Vehicle_Code,
 (select vm.rto_no from TBL_VEHICLE_MASTER vm where vm.row_id=ls.ls_vehicleno2vehicle) as LsVehicleNo2Vehicle_Text,
 ls.ls_executive2contact as LsExecutive_Code,
 (select  salutation + c.fname from TBL_CONTACT c where c.row_id=ls.ls_executive2contact ) as LsExecutive_Text,
 ls.is_gdm_create,

CASE 
    WHEN ISNULL(ls.is_gdm_create, 0) = 1 
        THEN CAST(1 AS bit)
    ELSE CAST(0 AS bit)
END AS IsDisable


 from TBL_LOADINGSHEET_HEAD ls
 --left join TBL_LOADINGSHEET_DETAILS ld on ld.ls_detail2_ls_head=ls.row_id
 where ls.row_id=@nEntityRowId

 --details records tbl_gdm_details
 select
 ld.row_id,
 ld.ls_detail2_ls_head,
 ld.ls_detail2lr_head as RouteDet2LrHead_Code
 ,lr.lr_id as RouteDet2LrHead_Text
 ,lrto.branch_name as ToBranch
 ,lrfr.branch_name as FromBranch
 ,lrst.name as LrStatus
 ,isnull(ld.is_exclude,0) as is_exclude
 ,isnull(ld.exclude_remmark,'') as exclude_remmark,
 --lr.creation_dt as LrCreateDate
 CONVERT(varchar(10), lr.creation_dt, 23) AS LrCreateDate
 ,isnull(lrtye.name,'') as LrType
 ,isnull(lrdtype.name,'') as LrDeliveryType

  from TBL_LOADINGSHEET_DETAILS ld
  left join tbl_lr_head lr on ld.ls_detail2lr_head=lr.row_id
  left join tbl_branch lrfr on lrfr.row_id=lr.lr_frm2branch
  left join tbl_branch lrto on lrto.row_id=lr.lr_to2branch
  left join TBL_APP_LIST_ELM lrst on lrst.row_id=lr.lr_ops_status2app_elm
  left join TBL_APP_LIST_ELM lrtye on lrtye.row_id=lr.lr_type2app_elm
left join TBL_APP_LIST_ELM lrdtype on lrdtype.row_id=lr.lr_del_typ2app_elm


 where ld.ls_detail2_ls_head=@nEntityRowId
   goto Normal_Exit;  
  
Custom_Error_Exit:  
 --  throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
