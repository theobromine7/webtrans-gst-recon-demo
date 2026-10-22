
--select * from tbl_ledgers where sub_name='ANL PARCEL SERVICE'
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetAvaialbrLr_Forloadingsheet' and type = 'P')
begin
   drop procedure lgt_sp_GetAvaialbrLr_Forloadingsheet;
end

go
--select * from tbl_branch where branch_name like '%hub%'
-- lgt_sp_GetAvaialbrLr_Forloadingsheet 268436334,268436325,123
create PROCEDURE [dbo].lgt_sp_GetAvaialbrLr_Forloadingsheet  
     @ToBranch BIGINT 
	,@nLoginBranch int=null
	,@nLoginUser int=null
AS
BEGIN
    SET NOCOUNT ON;
		declare @lrstatuscrossing int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');
		declare @lrstatusbooking int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
		--select * from TBL_APP_LIST_ELM where elm_ref='CROSSING'
		--select * from TBL_APP_LIST where row_id=268435461
    select   distinct top 
	lr.row_id as Code ,
	lr.lr_id as Text ,
	frbr.branch_name as FromBranch,
	tobr.branch_name as ToBranch
	,listst.name as LrStatus
	,lr.creation_dt as LrCreateDate
	,isnull(lrtype.name,'') as LrType
	,isnull(lrdtype.name,'') as LrDeliveryType
	from tbl_lr_head lr
	inner join tbl_branch frbr on frbr.row_id=	lr.lr_frm2branch
	inner join tbl_branch tobr on tobr.row_id=	lr.lr_to2branch
	inner join TBL_APP_LIST_ELM listst on listst.row_id=lr.lr_ops_status2app_elm
	left join TBL_APP_LIST_ELM lrtype on lrtype.row_id=lr.lr_type2app_elm
	left join TBL_APP_LIST_ELM lrdtype on lrdtype.row_id=lr.lr_del_typ2app_elm
	--LrDeliveryType
	where
	lr.current_branch=@nLoginBranch and

	isnull(lr.isincludeinls,0) <>1 and 
	 lr.lr_ops_status2app_elm in(@lrstatuscrossing,   @lrstatusbooking) 
	 and lr.lr_to2branch in (
	 select  GcTo.row_id from tbl_route_file_gdm_master g inner join 
 tbl_route_file_detail d on g.row_id = d.route_file_gdm_master_id  inner join
 tbl_branch Gf on gf.row_id = g.gdm_from_branch_id  inner join
 tbl_branch Gt on gt.row_id = g.gdm_to_branch_id   inner join 
 tbl_branch GcTo on GcTo.row_id = d.to_allowed_station_branch_id
  
 where gf.row_id = @nLoginBranch  and gt.row_id =@ToBranch
	 )
   
   order by lr.creation_dt  asc
END
GO

