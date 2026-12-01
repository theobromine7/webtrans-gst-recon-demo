if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[SP_LRPrint]') and type in (N'P'))
    drop procedure [dbo].[SP_LRPrint];
go


-- Example:  exec dbo.SP_LRPrint '2611300002'      (CN number)
--           exec dbo.SP_LRPrint '806087549'       (CN row id, as sent by the Consignment page)

-- ---------------------------------------------------------------------------
-- helper functions: amount in words (Indian system) for the print
-- ---------------------------------------------------------------------------
if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[fn_LRPrint_AmountInWords]') and type in (N'FN'))
    drop function [dbo].[fn_LRPrint_AmountInWords];
go

if exists (select 1 from sys.objects where object_id = object_id(N'[dbo].[fn_LRPrint_Words999]') and type in (N'FN'))
    drop function [dbo].[fn_LRPrint_Words999];
go

create function [dbo].[fn_LRPrint_Words999](@n int)
returns varchar(100)
as
begin
    declare @h int = @n / 100;
    declare @t int = @n % 100;
    declare @w varchar(100) = '';

    if @h > 0
        set @w = choose(@h, 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN', 'EIGHT', 'NINE') + ' HUNDRED';

    if @t > 0
    begin
        if @w <> '' set @w = @w + ' ';

        if @t < 20
            set @w = @w + choose(@t, 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN', 'EIGHT', 'NINE', 'TEN',
                                     'ELEVEN', 'TWELVE', 'THIRTEEN', 'FOURTEEN', 'FIFTEEN', 'SIXTEEN', 'SEVENTEEN', 'EIGHTEEN', 'NINETEEN');
        else
        begin
            set @w = @w + choose(@t / 10 - 1, 'TWENTY', 'THIRTY', 'FORTY', 'FIFTY', 'SIXTY', 'SEVENTY', 'EIGHTY', 'NINETY');
            if @t % 10 > 0
                set @w = @w + ' ' + choose(@t % 10, 'ONE', 'TWO', 'THREE', 'FOUR', 'FIVE', 'SIX', 'SEVEN', 'EIGHT', 'NINE');
        end
    end

    return @w;
end
go

create function [dbo].[fn_LRPrint_AmountInWords](@Amount decimal(18, 2))
returns varchar(400)
as
begin
    declare @rupees bigint = floor(abs(isnull(@Amount, 0)));
    declare @paise int = cast(round((abs(isnull(@Amount, 0)) - floor(abs(isnull(@Amount, 0)))) * 100, 0) as int);
    declare @w varchar(400) = '';

    if @rupees >= 10000000
        set @w = @w + dbo.fn_LRPrint_Words999(cast(@rupees / 10000000 as int)) + ' CRORE ';
    if (@rupees % 10000000) / 100000 > 0
        set @w = @w + dbo.fn_LRPrint_Words999(cast((@rupees % 10000000) / 100000 as int)) + ' LAKH ';
    if (@rupees % 100000) / 1000 > 0
        set @w = @w + dbo.fn_LRPrint_Words999(cast((@rupees % 100000) / 1000 as int)) + ' THOUSAND ';
    if @rupees % 1000 > 0
        set @w = @w + dbo.fn_LRPrint_Words999(cast(@rupees % 1000 as int)) + ' ';

    if @w = '' set @w = 'ZERO ';

    set @w = @w + 'RUPEES';

    if @paise > 0
        set @w = @w + ' AND ' + dbo.fn_LRPrint_Words999(@paise) + ' PAISE';

    return @w + ' ONLY';
end
go

create procedure [dbo].[SP_LRPrint]
(
    @LRNo varchar(150)
)
as
begin
    set nocount on;

    declare @nLrRowId int;

    set @LRNo = ltrim(rtrim(isnull(@LRNo, '')));

    -- 1) the LR / CN number (e.g. 2611300002)
    select top 1 @nLrRowId = lr.row_id
    from dbo.TBL_LR_HEAD lr with(nolock)
    where lr.lr_id = @LRNo
    order by lr.row_id desc;

    -- 2) otherwise the CN row id (the Consignment page sends lrHead.RowId, e.g. 806087549)
    if @nLrRowId is null and try_convert(int, @LRNo) is not null
    begin
        select top 1 @nLrRowId = lr.row_id
        from dbo.TBL_LR_HEAD lr with(nolock)
        where lr.row_id = try_convert(int, @LRNo);
    end

    -- used for the per-kg rate printed in the item block
    declare @nFreight decimal(18, 2) = isnull((
        select sum(isnull(lrc.amount, 0))
        from dbo.TBL_LR_CHARGES lrc with(nolock)
        inner join dbo.TBL_CHRG_HEAD ch with(nolock)
            on ch.row_id = lrc.lr_chrg_hd2chrg_hd
        where lrc.lr_chrg_item2lr_head = @nLrRowId
          and upper(ch.chrg_code) = '@FRT'
    ), 0);

    declare @nChargedWt decimal(18, 2) = isnull((
        select sum(isnull(ld.item_charged_wt, 0))
        from dbo.TBL_LR_DETAILS ld with(nolock)
        where ld.lr_details2lr_head = @nLrRowId
    ), 0);

    select
        lr.row_id,
        isnull(lr.lr_id, '') as LRNo,
        isnull(convert(varchar(19), lr.creation_dt, 120),
               convert(varchar(19), lr.entry_date, 120)) as LRDate,
        isnull(fromBranch.branch_name, '') as FromBranch,
        isnull(toBranch.branch_name, '') as ToBranch,
        isnull(toCity.city_name, '') as Destination,
        isnull(deliveryArea.name, '') as DeliveryArea,
        isnull(lr.reference_no, '') as RefNo,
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
        isnull(deliveryType.name, '') as DeliveryType,
        isnull(modeOfPayment.name, '') as ModeOfPayment,
        isnull(transportMode.name, '') as TransportMode,
        isnull(lr.invoice_no, '') as InvoiceNo,
        isnull(lr.invoice_value, 0) as InvoiceValue,
        isnull(lr.lr_total_qty, 0) as Qty,
        isnull(lr.lr_total_weight, 0) as Weight,
        isnull(lr.remarks, '') as Remarks,
        isnull(lr.cod_amount, 0) as CodAmount,
        isnull(lr.grand_total, 0) as GrandTotal,
        dbo.fn_LRPrint_AmountInWords(isnull(lr.grand_total, 0)) as AmountInWords,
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
        format(getdate(), 'dd/MM/yyyy hh:mm tt', 'en-US') as PrintDateTime,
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
    left join dbo.TBL_BRANCH fromBranch with(nolock)
        on fromBranch.row_id = lr.lr_frm2branch
    left join dbo.TBL_BRANCH toBranch with(nolock)
        on toBranch.row_id = lr.lr_to2branch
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
    left join dbo.TBL_APP_LIST_ELM deliveryType with(nolock)
        on deliveryType.row_id = lr.lr_del_typ2app_elm
    left join dbo.TBL_APP_LIST_ELM modeOfPayment with(nolock)
        on modeOfPayment.row_id = lr.lr_payment_mode2app_elm
    left join dbo.TBL_APP_LIST_ELM transportMode with(nolock)
        on transportMode.row_id = lr.lr_transmode2app_elm
    left join dbo.TBL_BUS_CUST consignor with(nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    outer apply (
        select top 1 a.line1, a.line2, a.pincode, a.address2area, a.address2state
        from dbo.TBL_ADDRESS a with(nolock)
        where a.party2bus_cust = consignor.row_id
        order by a.row_id
    ) consignorAddress
    left join dbo.TBL_AREA consignorArea with(nolock)
        on consignorArea.row_id = consignorAddress.address2area
    left join dbo.TBL_STATE consignorState with(nolock)
        on consignorState.row_id = consignorAddress.address2state
    left join dbo.TBL_BUS_CUST consignee with(nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    outer apply (
        select top 1 a.line1, a.line2, a.pincode, a.address2area, a.address2state
        from dbo.TBL_ADDRESS a with(nolock)
        where a.party2bus_cust = consignee.row_id
        order by a.row_id
    ) consigneeAddress
    left join dbo.TBL_AREA consigneeArea with(nolock)
        on consigneeArea.row_id = consigneeAddress.address2area
    left join dbo.TBL_STATE consigneeState with(nolock)
        on consigneeState.row_id = consigneeAddress.address2state
    left join dbo.TBL_USER [user] with(nolock)
        on [user].row_id = lr.lr_create2user
    where lr.row_id = @nLrRowId;

    select
        isnull(ld.row_id, 0) as RowId,
        isnull(ld.item_desc, '') as ItemDescription,
        isnull(ld.item_qty, 0) as Quantity,
        isnull(ld.item_act_wt, 0) as ActualWeight,
        isnull(ld.item_charged_wt, 0) as ChargedWeight,
        case when @nChargedWt > 0 then cast(@nFreight / @nChargedWt as decimal(18, 2)) else 0 end as Rate,
        isnull(ld.invoice_no, '') as InvoiceNo,
        isnull(ld.invoice_amt, 0) as InvoiceValue,
        isnull(ld.eway_bill_no, '') as EwayBillNo,
        isnull(packageType.elm_ref, '') as PackageType
    from dbo.TBL_LR_DETAILS ld with(nolock)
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
      and upper(ch.title) not in ('CGST', 'SGST', 'IGST', 'UGST', 'S TAX')
    group by ch.title, ch.chrg_code
    order by ch.title;
end
go
