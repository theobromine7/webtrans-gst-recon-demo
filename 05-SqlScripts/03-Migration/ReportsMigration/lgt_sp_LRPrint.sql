if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[SP_LRPrint]') and type in (N'P'))
    drop procedure [dbo].[SP_LRPrint];
go

create procedure [dbo].[SP_LRPrint]
(
    @LRNo varchar(150)
)
as
begin
    set nocount on;

    declare @nLrRowId int;

    select top 1 @nLrRowId = lr.row_id
    from dbo.TBL_LR_HEAD lr with(nolock)
    where lr.lr_id = @LRNo
       or (try_convert(int, @LRNo) is not null
           and lr.row_id = try_convert(int, @LRNo))
    order by lr.row_id desc;

    select
        lr.row_id,
        isnull(transporter.bus_cust_id, '') as TransporterID,
        isnull(transporterAccount.name, '') as TransporterName,
        isnull(transporterAddress.line1, '') +
            case
                when nullif(transporterAddress.line1, '') is not null
                 and nullif(transporterAddress.line2, '') is not null then ' '
                else ''
            end +
            isnull(transporterAddress.line2, '') as TransporterAddress,
        isnull(fromBranch.branch_name, '') as TransporterBranchName,
        isnull(branchAddress.line1, '') +
            case
                when nullif(branchAddress.line1, '') is not null
                 and nullif(branchAddress.line2, '') is not null then ' '
                else ''
            end +
            isnull(branchAddress.line2, '') as TransporterBranchAddress,
        isnull(transporterAccount.web_address, '') as TransporterWeblink,
        isnull(transporterAccount.phone_nos, '') as TransporterPhoneNo,
        isnull(transporterAccount.gstin, '') as GSTIN,
        isnull(transporterAccount.pan, '') as PAN,
        isnull(transporterAccount.email_id, '') as EmailId,
        cast('' as varchar(1000)) as TermsConditions,
        isnull(lr.lr_id, '') as LRNo,
        isnull(convert(varchar(19), lr.creation_dt, 120),
               convert(varchar(19), lr.entry_date, 120)) as LRDate,
        isnull(fromBranch.branch_name, '') as FromBranch,
        isnull(toBranch.branch_name, '') as ToBranch,
        isnull(collectionArea.name, '') as CollectionArea,
        isnull(toCity.city_name, '') as Destination,
        isnull(deliveryArea.name, '') as DeliveryArea,
        isnull(lr.reference_no, '') as RefNo,
        isnull(indent.lr_id, '') as IndentNumber,
        isnull(lr.ConsigneeMobileNo, '') as ConsigneeMobile,
        isnull(lr.ConsignorMobileNo, '') as ConsignorMobile,
        coalesce(nullif(lr.consignor_name, ''), consignor.cust_name, '') as ConsignorName,
        isnull(consignor.cust_name, '') as ConsignorCustName,
        isnull(consignorAddress.line1, '') as ConsignorAddressLine1,
        isnull(consignorAddress.line2, '') as ConsignorAddressLine2,
        isnull(consignorArea.name, '') as ConsignorArea,
        isnull(consignorState.state_name, '') as ConsignorState,
        isnull(consignorAddress.pincode, '') as ConsignorPincode,
        isnull(lr.consignor_gst_no, '') as ConsignorGSTIN,
        isnull(consignor.phone_nos, '') as ConsignorPhone,
        coalesce(nullif(lr.consignee_name, ''), consignee.cust_name, '') as ConsigneeName,
        isnull(consignee.cust_name, '') as ConsigneeCustName,
        isnull(consigneeAddress.line1, '') as ConsigneeAddressLine1,
        isnull(consigneeAddress.line2, '') as ConsigneeAddressLine2,
        isnull(consigneeArea.name, '') as ConsigneeArea,
        isnull(consigneeState.state_name, '') as ConsigneeState,
        isnull(consigneeAddress.pincode, '') as ConsigneePincode,
        isnull(lr.consignee_gst_no, '') as ConsigneeGSTIN,
        isnull(consignee.phone_nos, '') as ConsigneePhone,
        isnull(vm.rto_no, '') as VehicleNo,
        isnull(vehicleType.type_id, '') as VehicleType,
        isnull(payType.name, '') as PaymentType,
        isnull(payableBy.name, '') as PayableBy,
        isnull(lrType.name, '') as LrType,
        isnull(deliveryType.name, '') as DeliveryType,
        isnull(modeOfPayment.name, '') as ModeOfPayment,
        isnull(transportMode.name, '') as TransportMode,
        isnull(lr.invoice_no, '') as InvoiceNo,
        isnull(lr.invoice_value, 0) as InvoiceValue,
        isnull(lr.lr_total_qty, 0) as Qty,
        isnull(lr.lr_total_weight, 0) as Weight,
        isnull((
            select sum(isnull(ld.item_act_wt, 0))
            from dbo.TBL_LR_DETAILS ld with(nolock)
            where ld.lr_details2lr_head = lr.row_id
        ), 0) as TotalActualWeight,
        isnull((
            select sum(isnull(ld.item_charged_wt, 0))
            from dbo.TBL_LR_DETAILS ld with(nolock)
            where ld.lr_details2lr_head = lr.row_id
        ), 0) as TotalChargedWeight,
        isnull((
            select sum(isnull(ld.invoice_amt, 0))
            from dbo.TBL_LR_DETAILS ld with(nolock)
            where ld.lr_details2lr_head = lr.row_id
        ), 0) as TotalInvoiceValue,
        isnull(lr.remarks, '') as Remarks,
        cast('' as varchar(100)) as LoadingReach,
        cast('' as varchar(100)) as UnloadingReach,
        isnull(lr.cod_amount, 0) as CodAmount,
        isnull(lr.grand_total, 0) as GrandTotal,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(isnull(ch.chrg_code, '')) <> '@FRT'
              and upper(isnull(ch.title, '')) not in ('CGST', 'SGST', 'IGST', 'UGST', 'S TAX')
        ), 0) as OtherChargesTotal,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) = '@FRT'
        ), 0) as Freight,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) = '@FOV'
        ), 0) as FOV,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@FCG', '@FUEL')
        ), 0) as FuelCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@PDC', '@PRIME')
        ), 0) as PrimeCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) = '@HAM'
        ), 0) as Hamali,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) = '@ODA'
        ), 0) as ODA,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@DCH', '@SDC')
        ), 0) as DeliveryCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@OTH', '@OTHER')
        ), 0) as OtherCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@DWB', '@STT')
        ), 0) as DWBCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@PUC', '@PICK')
        ), 0) as PickupCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.chrg_code) in ('@ERC', '@EWY', '@WBC')
        ), 0) as EwayCharge,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.title) = 'CGST'
        ), 0) as CGST,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.title) = 'SGST'
        ), 0) as SGST,
        isnull((
            select sum(isnull(lrc.amount, 0))
            from dbo.TBL_LR_CHARGES lrc with(nolock)
            inner join dbo.TBL_CHRG_HEAD ch with(nolock)
                on ch.row_id = lrc.lr_chrg_hd2chrg_hd
            where lrc.lr_chrg_item2lr_head = lr.row_id
              and upper(ch.title) = 'IGST'
        ), 0) as IGST,
        isnull([user].login_id, '') as UserName,
        isnull((
            select stuff((
                select ', ' + ltrim(rtrim(ld.eway_bill_no))
                from dbo.TBL_LR_DETAILS ld with(nolock)
                where ld.lr_details2lr_head = lr.row_id
                  and isnull(ld.eway_bill_no, '') <> ''
                for xml path(''), type
            ).value('.', 'varchar(max)'), 1, 2, '')
        ), '') as EwayBillNo
    from dbo.TBL_LR_HEAD lr with(nolock)
    left join dbo.TBL_BUS_CUST transporter with(nolock)
        on transporter.row_id = lr.customer2bus_cust
    left join dbo.TBL_BUS_ACC transporterAccount with(nolock)
        on transporterAccount.row_id = lr.lr_created_for2account
    left join dbo.TBL_ADDRESS transporterAddress with(nolock)
        on transporterAddress.row_id = transporterAccount.account2primary_addr
    left join dbo.TBL_INDENT_HEAD indent with(nolock)
        on indent.row_id = lr.indentid2Indent_Head
    left join dbo.TBL_BRANCH fromBranch with(nolock)
        on fromBranch.row_id = lr.lr_frm2branch
    left join dbo.TBL_ADDRESS branchAddress with(nolock)
        on branchAddress.row_id = fromBranch.br_primary_add2address
    left join dbo.TBL_BRANCH toBranch with(nolock)
        on toBranch.row_id = lr.lr_to2branch
    left join dbo.TBL_ADDRESS collectionAddress with(nolock)
        on collectionAddress.row_id = lr.lr_coll_addr2adderss
    left join dbo.TBL_AREA collectionArea with(nolock)
        on collectionArea.row_id = collectionAddress.address2area
    left join dbo.TBL_CITY toCity with(nolock)
        on toCity.row_id = lr.lr_tocity
    left join dbo.TBL_AREA deliveryArea with(nolock)
        on deliveryArea.row_id = lr.lr_del_area2area
    left join dbo.TBL_VEHICLE_MASTER vm with(nolock)
        on vm.row_id = lr.lr_vehicle2vehicle
    left join dbo.TBL_VEHICLE_TYPE vehicleType with(nolock)
        on vehicleType.row_id = lr.lr_vehicle_type2app_elm
    left join dbo.TBL_APP_LIST_ELM payType with(nolock)
        on payType.row_id = lr.lr_payment_type2app_elm
    left join dbo.TBL_APP_LIST_ELM payableBy with(nolock)
        on payableBy.row_id = lr.lr_payable2app_elm
    left join dbo.TBL_APP_LIST_ELM lrType with(nolock)
        on lrType.row_id = lr.lr_type2app_elm
    left join dbo.TBL_APP_LIST_ELM deliveryType with(nolock)
        on deliveryType.row_id = lr.lr_del_typ2app_elm
    left join dbo.TBL_APP_LIST_ELM modeOfPayment with(nolock)
        on modeOfPayment.row_id = lr.lr_payment_mode2app_elm
    left join dbo.TBL_APP_LIST_ELM transportMode with(nolock)
        on transportMode.row_id = lr.lr_transmode2app_elm
    left join dbo.TBL_BUS_CUST consignor with(nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    left join dbo.TBL_ADDRESS consignorAddress with(nolock)
        on consignorAddress.party2bus_cust = consignor.row_id
    left join dbo.TBL_AREA consignorArea with(nolock)
        on consignorArea.row_id = consignorAddress.address2area
    left join dbo.TBL_STATE consignorState with(nolock)
        on consignorState.row_id = consignorAddress.address2state
    left join dbo.TBL_BUS_CUST consignee with(nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    left join dbo.TBL_ADDRESS consigneeAddress with(nolock)
        on consigneeAddress.party2bus_cust = consignee.row_id
    left join dbo.TBL_AREA consigneeArea with(nolock)
        on consigneeArea.row_id = consigneeAddress.address2area
    left join dbo.TBL_STATE consigneeState with(nolock)
        on consigneeState.row_id = consigneeAddress.address2state
    left join dbo.TBL_USER [user] with(nolock)
        on [user].row_id = lr.lr_create2user
    where lr.row_id = @nLrRowId;

    select
        row_number() over(order by ld.row_id) as SrNo,
        isnull(ld.row_id, 0) as RowId,
        isnull(ld.item_desc, '') as ItemDescription,
        isnull(itemType.name, '') as ItemType,
        isnull(ld.item_qty, 0) as Quantity,
        isnull(ld.item_act_wt, 0) as ActualWeight,
        isnull(ld.item_charged_wt, 0) as ChargedWeight,
        isnull(units.name, '') as Unit,
        isnull(ld.item_rate, 0) as Rate,
        isnull(ld.invoice_no, '') as InvoiceNo,
        isnull(ld.invoice_amt, 0) as InvoiceValue,
        isnull(ld.eway_bill_no, '') as EwayBillNo,
        isnull(packageType.name, '') as PackageType
    from dbo.TBL_LR_DETAILS ld with(nolock)
    left join dbo.TBL_APP_LIST_ELM itemType with(nolock)
        on itemType.row_id = ld.lr_items2app_elm
    left join dbo.TBL_APP_LIST_ELM units with(nolock)
        on units.row_id = ld.lr_gen_units2app_elm
    left join dbo.TBL_APP_LIST_ELM packageType with(nolock)
        on packageType.row_id = ld.lr_pkg_type2app_elm
    where ld.lr_details2lr_head = @nLrRowId
    order by ld.row_id;

    select
        isnull(ch.title, ch.chrg_code) as ChargeName,
        upper(isnull(ch.chrg_code, '')) as ChargeCode,
        isnull(sum(lrc.amount), 0) as ChargeAmount
    from dbo.TBL_LR_CHARGES lrc with(nolock)
    inner join dbo.TBL_CHRG_HEAD ch with(nolock)
        on ch.row_id = lrc.lr_chrg_hd2chrg_hd
    where lrc.lr_chrg_item2lr_head = @nLrRowId
      and upper(isnull(ch.chrg_code, '')) <> '@FRT'
      and upper(ch.title) not in ('CGST', 'SGST', 'IGST', 'UGST', 'S TAX')
    group by ch.title, ch.chrg_code
    order by ch.title;
end
go
