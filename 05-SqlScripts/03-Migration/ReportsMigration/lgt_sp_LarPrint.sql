if exists (
    select 1
    from sys.objects
    where object_id = object_id(N'[dbo].[SP_LARPrint]')
      and type = N'P'
)
    drop procedure dbo.SP_LARPrint;
go

--    SP_LARPrint '2615100026'   

create procedure dbo.SP_LARPrint
(
    @LARNo varchar(150)
)
as
begin
    set nocount on;

    declare @LARRowId int;

    select top 1 @LARRowId = lar.row_id
    from dbo.TBL_LAR_HEAD lar with (nolock)
    where (try_convert(int, @LARNo) is not null
           and lar.row_id = try_convert(int, @LARNo))
       or convert(varchar(150), lar.lar_numer) = @LARNo
    order by lar.row_id desc;

    select
        lar.row_id as RowId,
        isnull(convert(varchar(150), lar.lar_numer), '') as LARNo,
        isnull(convert(varchar(19), lar.create_dt, 120), '') as LARDate,
        isnull(gdm.gdm_id, '') as GDMNo,
        isnull(lhs.lhs_no, '') as LHSNo,
        isnull(status.name, '') as Status,
        isnull(createdBranch.branch_name, '') as CreatedBranch,
        isnull(unloadingBranch.branch_name, '') as UnloadingBranch,
        isnull(godown.branch_name, '') as Godown,
        isnull(vehicle.rto_no, '') as VehicleNo,
        isnull(account.name, '') as CompanyName,
        isnull(accountAddress.line1, '') +
            case
                when nullif(accountAddress.line1, '') is not null
                 and nullif(accountAddress.line2, '') is not null then ' '
                else ''
            end +
            isnull(accountAddress.line2, '') as CompanyAddress,
        isnull(account.phone_nos, '') as CompanyPhone,
        isnull(account.gstin, '') as CompanyGSTIN,
        isnull(unloader.salutation + ' ', '') +
            isnull(unloader.fname + ' ', '') +
            isnull(unloader.lname, '') as Unloader,
        isnull(supervisor.cust_name, '') as Supervisor,
        isnull(convert(varchar(10), lar.gdm_eta, 23), '') as GDMExpectedDate,
        isnull(convert(varchar(10), lar.unloaddate, 23), '') as UnloadingStartDate,
        isnull(convert(varchar(10), lar.UnloadingComplete, 23), '') as UnloadingCompleteDate,
        isnull(lar.PlannedTransitDays, 0) as PlannedTransitDays,
        isnull(lar.transit_days, 0) as ActualTransitDays,
        isnull(lar.TransitDelay, 0) as TransitDelay,
        isnull(lar.PenalityAmt, 0) as PenaltyAmount,
        isnull(lar.Scanned_Total_QTY, 0) as ScannedTotalQty,
        isnull(lar.remarks, '') as Remarks,
        isnull([user].login_id, '') as CreatedBy
    from dbo.TBL_LAR_HEAD lar with (nolock)
    left join dbo.TBL_GDM_HEAD gdm with (nolock)
        on gdm.row_id = lar.lar_gdm2gdm
    left join dbo.TBL_LHS_HEAD lhs with (nolock)
        on lhs.row_id = lar.lar_lhs2lhs_head
    left join dbo.TBL_APP_LIST_ELM status with (nolock)
        on status.row_id = lar.lar_status2app_elm
    left join dbo.TBL_BRANCH createdBranch with (nolock)
        on createdBranch.row_id = lar.lar_created2branch
    left join dbo.TBL_BRANCH unloadingBranch with (nolock)
        on unloadingBranch.row_id = lar.lar_unloaded2branch
    left join dbo.TBL_BRANCH godown with (nolock)
        on godown.row_id = lar.lar_godown2branch
    left join dbo.TBL_VEHICLE_MASTER vehicle with (nolock)
        on vehicle.row_id = gdm.gdm_vehicle2vehicle
    left join dbo.TBL_BUS_ACC account with (nolock)
        on account.row_id = lar.lar_created2bus_acc
    left join dbo.TBL_ADDRESS accountAddress with (nolock)
        on accountAddress.row_id = account.account2primary_addr
    left join dbo.TBL_CONTACT unloader with (nolock)
        on unloader.row_id = lar.lar_unloader2contact
    left join dbo.TBL_BUS_CUST supervisor with (nolock)
        on supervisor.row_id = lar.lar_unloader2bus_cust
    left join dbo.TBL_USER [user] with (nolock)
        on [user].row_id = lar.lar_created2user
    where lar.row_id = @LARRowId;

    select
        row_number() over (order by larDetail.row_id) as SrNo,
        isnull(lr.lr_id, '') as LRNo,
        isnull(lrDetail.invoice_no, '') as InvoiceNo,
        coalesce(nullif(lr.consignor_name, ''), consignor.cust_name, '') as Consignor,
        coalesce(nullif(lr.consignee_name, ''), consignee.cust_name, '') as Consignee,
        isnull(larDetail.qty_disp, 0) as DispatchedQty,
        isnull(larDetail.good_qty_rec, 0) as GoodQtyReceived,
        isnull(larDetail.bad_qty_rec, 0) as DamagedQty,
        isnull(larDetail.ShortQuantity, 0) as ShortQty,
        isnull(larDetail.Scanned_QTY, 0) as ScannedQty,
        isnull(item.name, '') as Item,
        isnull(packageType.name, '') as PackageType,
        isnull(itemStatus.status, '') as DeliveryStatus,
        isnull(larDetail.remark, '') as DetailRemarks
    from dbo.TBL_LAR_DETAILS larDetail with (nolock)
    left join dbo.TBL_GDM_DETAILS gdmDetail with (nolock)
        on gdmDetail.row_id = larDetail.lar_details2gdm_details
    left join dbo.TBL_LR_HEAD lr with (nolock)
        on lr.row_id = gdmDetail.lr_dispatched2lr_head
    left join dbo.TBL_BUS_CUST consignor with (nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    left join dbo.TBL_BUS_CUST consignee with (nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    left join dbo.TBL_LR_DETAILS lrDetail with (nolock)
        on lrDetail.row_id = gdmDetail.gdm_ref2lr_details
    left join dbo.TBL_APP_LIST_ELM item with (nolock)
        on item.row_id = lrDetail.lr_items2app_elm
    left join dbo.TBL_APP_LIST_ELM packageType with (nolock)
        on packageType.row_id = lrDetail.lr_pkg_type2app_elm
    left join dbo.CaseStatus itemStatus with (nolock)
        on itemStatus.statusID = larDetail.lar_item_status2app_elm
    where larDetail.lar_details2lar_head = @LARRowId
    order by larDetail.row_id;

    select
        isnull(lr.lr_id, '') as LRNo,
        isnull(extra.invoice_no, '') as InvoiceNo,
        coalesce(nullif(lr.consignor_name, ''), consignor.cust_name, '') as Consignor,
        coalesce(nullif(lr.consignee_name, ''), consignee.cust_name, '') as Consignee,
        isnull(extraItem.name, '') as ExtraItem,
        isnull(packageType.name, '') as PackageType,
        isnull(extra.extra_qty, 0) as ExtraQty,
        isnull(extra.extra_damqty, 0) as DamagedQty,
        isnull(extraStatus.status, '') as Status,
        isnull(extra.remarks, '') as Remarks
    from dbo.TBL_LAR_EXTRA_DETAILS extra with (nolock)
    left join dbo.TBL_LR_HEAD lr with (nolock)
        on lr.row_id = extra.lar_extra2lr_head
    left join dbo.TBL_BUS_CUST consignor with (nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    left join dbo.TBL_BUS_CUST consignee with (nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    left join dbo.TBL_APP_LIST_ELM extraItem with (nolock)
        on extraItem.row_id = extra.lar_extraitem2app_elm
    left join dbo.TBL_APP_LIST_ELM packageType with (nolock)
        on packageType.row_id = extra.lar_extrapkgtype2app_elm
    left join dbo.CaseStatus extraStatus with (nolock)
        on extraStatus.statusID = extra.lar_extraitem_status2app_elm
    where extra.lar_extra2lar_head = @LARRowId
    order by extra.row_id;
end
go
