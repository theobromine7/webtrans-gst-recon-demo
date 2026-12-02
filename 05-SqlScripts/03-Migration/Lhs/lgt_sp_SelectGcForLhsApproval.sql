
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcForLhsApproval') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcForLhsApproval;
end

go

   -- lgt_sp_SelectGcForLhsApproval 200,'%%','%%','','268436333'
create procedure [dbo].[lgt_sp_SelectGcForLhsApproval](
   @nTopRows int,
   @sUserSearchText varchar(30),
   @sUmbrellaSearchText varchar(30),
   @sExcludeRowIds varchar(2000),
   @sLoginBranchRowId varchar(15)
)
as
begin try
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);

   declare @oAllowedGcTypes table (gc_type_row_id int);

   /* FTL GC types only - same lookup the shared SP uses for FTL_GDM */
   insert into @oAllowedGcTypes
      select b.row_id
      from tbl_app_list a, tbl_app_list_elm b
      where b.list_elm2app_list = a.row_id
      and   a.list_ref = 'LR_TYPES'
      and   b.elm_ref = 'FTL';

   select top (@nTopRows)
      a.row_id as Code,
      a.lr_id as Text,
      a.lr_id as ScannedGcId,
      1 as IsVerified,
      cast(a.creation_dt as varchar(10)) as LrCreatedDate,
      b.elm_ref as LrStatus,
      a.reference_no as Referenceid,

      /* destination - text for display, row id so the screen can set the ObjectReference */
      d.branch_name as LrToBranch,
      a.lr_to2branch as LrToBranch_Code,
      isnull((select city_name from TBL_CITY c where c.row_id = a.lr_tocity), '') as LrToCity,
      isnull(a.lr_tocity, -1) as LrToCity_Code,

      /* parties - on tbl_lr_head, lr_cor2bc_cust is the CONSIGNOR and lr_con2bc_cust the
         CONSIGNEE (see jwf_sp_lr_getEntityGraph, which the LR/CN screen itself reads).
         This procedure had the two the wrong way round, so the LHS approval screen showed
         every GC's parties reversed. Join e is lr_con2bc_cust, join f is lr_cor2bc_cust. */
      f.cust_name as LrConsignor,
      a.lr_cor2bc_cust as LrConsignor_Code,
      e.cust_name as LrConsignee,
      isnull(bp.cust_name, '') as LrBillingParty,
      isnull(a.lr_billingparty2bc_cust, -1) as LrBillingParty_Code,

      /* vehicle already on the LR (may be absent) and everything the LHS head needs with it */
      isnull(vm.rto_no, '') as Lrvehicle,
      isnull(a.lr_vehicle2vehicle, -1) as Lrvehicle_Code,
      isnull(vt.row_id, -1) as LrVehicleType_Code,
      isnull(vt.type_id, '') as LrVehicleType_Text,
      isnull(own.row_id, -1) as LrVehicleNature_Code,
      isnull(own.elm_ref, '') as LrVehicleNature_Text,
      isnull(vv.row_id, -1) as LrVehicleVendor_Code,
      isnull(vv.cust_name, '') as LrVehicleVendor_Text,
      isnull((select taxrate from tbl_tds_master tds where tds.row_id = vv.tds2tds_mastr), 0) as LrTdsPercentage,

      /* amounts and weights - the columns the web gdmDetails record is built from */
      a.invoice_value as LrInvoiceValue,
      a.grand_total as LrAmount,
      a.lr_total_qty as LrTotalQuantity,
      a.lr_total_weight as LrTotalWeight,
      (select name from tbl_area where a.lr_del_area2area = row_id) as LrDeliveryArea,
      a.lr_payment_type2app_elm as LrPaymentType_Code,
      (select name from tbl_app_list_elm where a.lr_payment_type2app_elm = row_id) as LrPaymentType_Text,
      (select name from tbl_app_list_elm where a.lr_del_typ2app_elm = row_id) as LrDeliveryType,
      (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrActualWeight,
      (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrOrginalQuantity,
      (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = a.row_id) as LrChargedWeight,
      (select top 1 row_id from tbl_lr_details where lr_details2lr_head = a.row_id) as LrDetail

   from tbl_lr_head a
        inner join tbl_app_list_elm b on a.lr_ops_status2app_elm = b.row_id
        inner join tbl_app_list_elm c on a.lr_payable2app_elm = c.row_id
        inner join tbl_branch d       on a.lr_to2branch = d.row_id
        inner join TBL_BUS_CUST e     on a.lr_con2bc_cust = e.row_id
        inner join TBL_BUS_CUST f     on a.lr_cor2bc_cust = f.row_id
        left  join TBL_BUS_CUST bp    on a.lr_billingparty2bc_cust = bp.row_id
        left  join TBL_VEHICLE_MASTER vm on a.lr_vehicle2vehicle = vm.row_id
        left  join TBL_VEHICLE_TYPE vt   on vm.vehicle2vehicle_type = vt.row_id
        left  join tbl_app_list_elm own  on vm.vehicle_ownership2app_elm = own.row_id
        left  join TBL_BUS_CUST vv       on vm.veh_vendor2account = vv.row_id
   where a.lr_current_br2site = @nLoginBranchRowId
   and   isnull(a.is_pod_created, 0) <> 1
   and   b.elm_ref in ('CROSSING','BOOKING')
   and   isnull(a.lr_type2app_elm, 268435540) in (select gc_type_row_id from @oAllowedGcTypes)
   and   a.lr_to2branch <> @nLoginBranchRowId
   and   1 = case
            when @sUserSearchText = '%' then 1
            when a.lr_id like @sUserSearchText then 1
            else 0
         end
   order by a.lr_id;

end try
begin catch
   select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
   raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go
