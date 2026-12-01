if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[SP_GDMPrint]') and type in (N'P'))
    drop procedure [dbo].[SP_GDMPrint];
go

create procedure [dbo].[SP_GDMPrint]
(
    @GDMNo varchar(150)
)
as
begin
    set nocount on;

    declare @nGdmRowId int;

    select top 1 @nGdmRowId = gh.row_id
    from dbo.TBL_GDM_HEAD gh with(nolock)
    where gh.gdm_id = @GDMNo
       or (try_convert(int, @GDMNo) is not null
           and gh.row_id = try_convert(int, @GDMNo))
    order by gh.row_id desc;

    select distinct
        gh.row_id,
        isnull(gh.gdm_id, '') as GDMNo,
        isnull(convert(varchar(19), gh.create_date, 120),
               convert(varchar(19), gh.entry_date, 120)) as GDMDate,
        isnull(fromBranch.branch_name, '') as FromBranch,
        isnull(toBranch.branch_name, '') as ToBranch,
        isnull(toCity.city_name, '') as Destination,
        isnull(vm.rto_no, isnull(gh.vehile_no, '')) as VehicleNo,
        isnull(vehicleVendor.cust_name, '') as VehicleVendor,
        isnull(vehicleType.type_id, '') as VehicleType,
        isnull(vehicleNature.name, '') as VehicleNature,
        isnull(gh.consolidateewaybills, '') as ConsolidatedEwayBillNo,
        isnull(gh.remarks, '') as Remarks,
        isnull(gh.note, '') as Note,
        isnull(gh.driver_name, '') as DriverName,
        isnull(gh.veh_cell_no, '') as DriverMobile,
        isnull([user].login_id, '') as PreparedBy,
        isnull([user].login_id, '') as UserName,
        isnull(lr.lr_id, '') as GCNo,
        isnull(convert(varchar(10), lr.creation_dt, 103), '') as GCDate,
        isnull(lr.reference_no, '') as RefNo,
        isnull((
            select top 1 pkg.elm_ref
            from dbo.TBL_LR_DETAILS lrd with(nolock)
            left join dbo.TBL_APP_LIST_ELM pkg with(nolock)
                on pkg.row_id = lrd.lr_pkg_type2app_elm
            where lrd.lr_details2lr_head = lr.row_id
            order by lrd.row_id
        ), '') as GCType,
        isnull(lr.lr_total_qty, 0) as Qty,
        isnull((
            select sum(isnull(lrd.item_act_wt, 0))
            from dbo.TBL_LR_DETAILS lrd with(nolock)
            where lrd.lr_details2lr_head = lr.row_id
        ), 0) as ActualWeight,
        isnull((
            select sum(isnull(lrd.item_charged_wt, 0))
            from dbo.TBL_LR_DETAILS lrd with(nolock)
            where lrd.lr_details2lr_head = lr.row_id
        ), 0) as ChargedWeight,
        isnull(consignor.cust_name, '') as Consignor,
        isnull(consignee.cust_name, '') as Consignee,
        isnull(area.name, '') as LrDestination,
        isnull(lr.invoice_value, 0) as InvoiceValue,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) = '@FRT'
        ), 0) as ToPayFreight,
        isnull((
            select stuff((
                select distinct ',' + ltrim(rtrim(lrd.eway_bill_no))
                from dbo.TBL_LR_DETAILS lrd with(nolock)
                where lrd.lr_details2lr_head = lr.row_id
                  and isnull(lrd.eway_bill_no, '') <> ''
                for xml path(''), type
            ).value('.', 'varchar(max)'), 1, 1, '')
        ), '') as EwayBill
    from dbo.TBL_GDM_HEAD gh with(nolock)
    left join dbo.TBL_BRANCH fromBranch with(nolock)
        on fromBranch.row_id = gh.gdm_from_br2branch
    left join dbo.TBL_BRANCH toBranch with(nolock)
        on toBranch.row_id = gh.gdm_to_br2branch
    left join dbo.TBL_CITY toCity with(nolock)
        on toCity.row_id = gh.gdm_city2city
    left join dbo.TBL_VEHICLE_MASTER vm with(nolock)
        on vm.row_id = gh.gdm_vehicle2vehicle
    left join dbo.TBL_BUS_CUST vehicleVendor with(nolock)
        on vehicleVendor.row_id = gh.gdm_veh2bus_cust
    left join dbo.TBL_VEHICLE_TYPE vehicleType with(nolock)
        on vehicleType.row_id = gh.gdm_vehicletype2vehicle_type
    left join dbo.TBL_APP_LIST_ELM vehicleNature with(nolock)
        on vehicleNature.row_id = gh.gdm_veh_own2app_elm
    left join dbo.TBL_USER [user] with(nolock)
        on [user].row_id = gh.gdm_create2user
    left join (
        select distinct gdm_det2gdm_head, lr_dispatched2lr_head
        from dbo.TBL_GDM_DETAILS with(nolock)
    ) gd
        on gd.gdm_det2gdm_head = gh.row_id
    left join dbo.TBL_LR_HEAD lr with(nolock)
        on lr.row_id = gd.lr_dispatched2lr_head
    left join dbo.TBL_BUS_CUST consignor with(nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    left join dbo.TBL_BUS_CUST consignee with(nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    left join dbo.TBL_AREA area with(nolock)
        on area.row_id = lr.lr_del_area2area
    where gh.row_id = @nGdmRowId;
end
go
