if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[SP_DRSPrint]') and type in (N'P'))
    drop procedure [dbo].[SP_DRSPrint];
go

create procedure [dbo].[SP_DRSPrint]
(
    @DRSNo varchar(150)
)
as
begin
    set nocount on;
    
    select distinct
        th.row_id,
        isnull(th.temposheet_no, '') as DRSNo,
        isnull(convert(varchar(10), th.tdate, 103),
               convert(varchar(10), th.createdatetime, 103)) as EntryDate,
        isnull(branch.branch_name, '') as BranchName,
        isnull(vm.rto_no, '') as VehicleNo,
        isnull(th.drivername, '') as DriverName,
        isnull(th.contactno, '') as DriverNumber,
        isnull(th.ConsolidateEwayBills, '') as ConsolidateEwayBill,
        isnull(lr.lr_id, '') as GCNo,
        isnull(convert(varchar(10), lr.creation_dt, 103), '') as GCDate,
        isnull(lr.reference_no, '') as RefNo,
        isnull(lr.lr_total_qty, 0) as Qty,
        isnull(lr.lr_total_weight, 0) as Wt,
        isnull(consignee.cust_name, '') as Consignee,
        isnull(payType.name, '') as PayType,
        isnull(lr.grand_total, 0) as Amount,
        isnull(td.walkin_partyname, '') as ReceiverSign,
        isnull((
            select sum(pc.amount)
            from dbo.TBL_TS_PURCHASE_CHARGES pc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = pc.ts_purchase_chrg2chrg_head
            where pc.ts_purchase_chrg2ts_head = th.row_id
              and upper(ch.chrg_code) = '@FRT'
        ), 0) as Freight,
        isnull((
            select sum(pc.amount)
            from dbo.TBL_TS_PURCHASE_CHARGES pc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = pc.ts_purchase_chrg2chrg_head
            where pc.ts_purchase_chrg2ts_head = th.row_id
              and upper(ch.chrg_code) = '@ADV'
        ), 0) as Advance,
        isnull((
            select sum(pc.amount)
            from dbo.TBL_TS_PURCHASE_CHARGES pc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = pc.ts_purchase_chrg2chrg_head
            where pc.ts_purchase_chrg2ts_head = th.row_id
              and upper(ch.chrg_code) = '@BAL'
        ), 0) as Balance,
        isnull([user].login_id, '') as UserName
    from dbo.TBL_TEMPOSHEET_HEAD th with(nolock)
    left join dbo.TBL_BRANCH branch with(nolock)
        on branch.row_id = th.ts_from2branch
    left join dbo.TBL_VEHICLE_MASTER vm with(nolock)
        on vm.row_id = th.ts_vehicle2vehicle
    left join dbo.TBL_USER [user] with(nolock)
        on [user].row_id = th.ts_create2user
    left join dbo.TBL_TEMPOSHEET_DET td with(nolock)
        on td.ts_det2ts_head = th.row_id
    left join dbo.TBL_LR_HEAD lr with(nolock)
        on lr.row_id = td.ts_det2lr_head
    left join dbo.tbl_bus_cust consignee with(nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    left join dbo.TBL_APP_LIST_ELM payType with(nolock)
        on payType.row_id = lr.lr_payment_type2app_elm
    where th.temposheet_no = @DRSNo
       or (try_convert(int, @DRSNo) is not null
           and th.row_id = try_convert(int, @DRSNo));
end
go
