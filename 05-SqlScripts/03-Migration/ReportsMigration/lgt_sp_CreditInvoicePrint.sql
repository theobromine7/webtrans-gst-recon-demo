if exists (
    select 1
    from sys.objects
    where object_id = object_id(N'[dbo].[SP_CreditInvoicePrint]')
      and type = N'P'
)
    drop procedure dbo.SP_CreditInvoicePrint;
go

create procedure dbo.SP_CreditInvoicePrint
(
    @InvoiceRowId int
)
as
begin
    set nocount on;

    select
        invoice.row_id as InvoiceRowId,
        isnull(invoice.challen_id, '') as InvoiceNo,
        invoice.create_dt as InvoiceDate,
        isnull(invoice.total_amount, 0) as TaxableAmount,
        isnull(invoice.CGST, 0) as CGST,
        isnull(invoice.SGST, 0) as SGST,
        isnull(invoice.IGST, 0) as IGST,
        isnull(invoice.UGST, 0) as UGST,
        isnull(invoice.Discount, 0) as Discount,
        isnull(invoice.roundup, 0) as RoundOff,
        isnull(invoice.grand_Total, 0) as GrandTotal,
        isnull(invoice.IRNNo, '') as IRNNo,
        case when isnull(invoice.issez, 0) = 1 then 'Yes' else 'No' end as IsSEZ,
        isnull(invoice.remark, '') as Remarks,
        isnull(invoiceType.name, '') as InvoiceType,
        isnull(transportMode.name, '') as TransportMode,
        isnull(customer.cust_name, '') as CustomerName,
        isnull(customer.phone_nos, '') as CustomerPhone,
        isnull(customerAddress.line1, '') +
            case when nullif(customerAddress.line1, '') is not null
                   and nullif(customerAddress.line2, '') is not null then ' ' else '' end +
            isnull(customerAddress.line2, '') as CustomerAddress,
        isnull(customerArea.name, '') as CustomerArea,
        isnull(customerAddress.pincode, '') as CustomerPincode,
        isnull(customerState.state_name, '') as CustomerState,
        isnull(coalesce(nullif(invoice.partygstno, ''),
                        nullif(customerAddress.gst_no, ''),
                        nullif(customer.billing_party_gst_no, ''), ''), '') as CustomerGSTIN,
        isnull(billingState.state_name, '') as BillingState,
        isnull(coalesce(nullif(billingState.state_name, ''), customerState.state_name, ''), '') as PlaceOfSupply,
        isnull(company.name, '') as CompanyName,
        isnull(companyAddress.line1, '') +
            case when nullif(companyAddress.line1, '') is not null
                   and nullif(companyAddress.line2, '') is not null then ' ' else '' end +
            isnull(companyAddress.line2, '') as CompanyAddress,
        isnull(company.gstin, '') as CompanyGSTIN,
        isnull(company.pan, '') as CompanyPAN,
        isnull(company.phone_nos, '') as CompanyPhone,
        isnull(company.email_id, '') as CompanyEmail,
        isnull(company.web_address, '') as CompanyWeb,
        isnull(company.name, '') as AccountName,
        isnull(companyAddress.pincode, '') as CompanyPincode,
        isnull(companyState.state_name, '') as CompanyState,
        isnull(branch.branch_name, '') as BranchName,
        isnull(department.name, '') as Department,
        isnull(createdBy.login_id, '') as CreatedBy,
        invoice.create_dt as EntryDate,
        isnull(recovery.fname + ' ' + recovery.lname, '') as RecoveryPerson
    from dbo.TBL_CHALLEN_HEAD_SALES invoice with (nolock)
    left join dbo.TBL_BUS_CUST customer with (nolock)
        on customer.row_id = invoice.chal_for2bus_cust
    left join dbo.TBL_ADDRESS customerAddress with (nolock)
        on customerAddress.row_id = invoice.party2adress
    left join dbo.TBL_AREA customerArea with (nolock)
        on customerArea.row_id = customerAddress.address2area
    left join dbo.TBL_STATE customerState with (nolock)
        on customerState.row_id = invoice.part2state
    left join dbo.TBL_STATE billingState with (nolock)
        on billingState.row_id = invoice.chal_for2billingState
    left join dbo.TBL_APP_LIST_ELM invoiceType with (nolock)
        on invoiceType.row_id = invoice.invoicetype2applist
    left join dbo.TBL_APP_LIST_ELM transportMode with (nolock)
        on transportMode.row_id = invoice.transport_mode2app_elm
    left join dbo.TBL_BUS_ACC company with (nolock)
        on company.row_id = invoice.chal_createdfor2bus_acc
    left join dbo.TBL_ADDRESS companyAddress with (nolock)
        on companyAddress.row_id = company.account2primary_addr
    left join dbo.TBL_STATE companyState with (nolock)
        on companyState.row_id = companyAddress.address2state
    left join dbo.TBL_BRANCH branch with (nolock)
        on branch.row_id = invoice.chal_createdby2branch
    left join dbo.TBL_BUS_DEPT department with (nolock)
        on department.row_id = invoice.chal_createdfor2bus_dept
    left join dbo.TBL_USER createdBy with (nolock)
        on createdBy.row_id = invoice.chal_createdby2user
    left join dbo.TBL_CONTACT recovery with (nolock)
        on recovery.row_id = invoice.assigne2contact
    where invoice.row_id = @InvoiceRowId;

    select
        row_number() over (order by detail.row_id) as SrNo,
        isnull(lr.lr_id, '') as LRNo,
        lr.creation_dt as LRDate,
        isnull(fromBranch.branch_name, '') as Origin,
        isnull(toBranch.branch_name, '') as Destination,
        isnull(consignor.cust_name, '') as Consignor,
        isnull(consignee.cust_name, '') as Consignee,
        isnull(lr.lr_total_qty, 0) as Quantity,
        isnull(lr.lr_total_weight, 0) as Weight,
        isnull(detail.BookingAmount, 0) as BookingAmount,
        isnull(detail.AdditionalCharges, 0) as AdditionalCharges,
        isnull(detail.CSAmount, 0) as TaxableAmount,
        isnull(detail.Discount, 0) as Discount,
        isnull(detail.CGST, 0) as CGST,
        isnull(detail.SGST, 0) as SGST,
        isnull(detail.IGST, 0) as IGST,
        isnull(detail.grand_Total, 0) as LineGrandTotal
    from dbo.TBL_CHALLEN_DETAILS_SALES detail with (nolock)
    inner join dbo.TBL_LR_HEAD lr with (nolock)
        on lr.row_id = detail.chal_for2challr_head
    left join dbo.TBL_BRANCH fromBranch with (nolock)
        on fromBranch.row_id = lr.lr_frm2branch
    left join dbo.TBL_BRANCH toBranch with (nolock)
        on toBranch.row_id = lr.lr_to2branch
    left join dbo.TBL_BUS_CUST consignor with (nolock)
        on consignor.row_id = lr.lr_cor2bc_cust
    left join dbo.TBL_BUS_CUST consignee with (nolock)
        on consignee.row_id = lr.lr_con2bc_cust
    where detail.chal_for2chal_head = @InvoiceRowId
    order by detail.row_id;

    select
        isnull(chargeHead.title, '') as ChargeName,
        isnull(lr.lr_id, 'Entire invoice') as LRNo,
        case when isnull(charge.is_allow, 0) = 1 then 'Yes' else 'No' end as IsIncluded,
        isnull(charge.charges_amount, 0) as ChargeAmount
    from dbo.TBL_CHALLEN_CHARGES_SALES charge with (nolock)
    left join dbo.TBL_CHRG_HEAD chargeHead with (nolock)
        on chargeHead.row_id = charge.chal_charges2charg_head
    left join dbo.TBL_LR_HEAD lr with (nolock)
        on lr.row_id = charge.chal_for2challr_head
    where charge.chal_for2chal_head = @InvoiceRowId
    order by charge.row_id;

    select
        isnull(chargeHead.title, '') as DeductionName,
        case
            when deduction.deduction_scope = 'BILL' then 'Entire invoice'
            else isnull(lr.lr_id, '')
        end as AppliesTo,
        isnull(deduction.deduction_amount, 0) as DeductionAmount,
        isnull(deduction.remark, '') as Remark
    from dbo.TBL_CHALLEN_DEDUCTION_SALES deduction with (nolock)
    inner join dbo.TBL_CHRG_HEAD chargeHead with (nolock)
        on chargeHead.row_id = deduction.deduction2chrg_head
    left join dbo.TBL_LR_HEAD lr with (nolock)
        on lr.row_id = deduction.chal_deduction2challr_head
    where deduction.chal_deduction2chal_head = @InvoiceRowId
    order by deduction.row_id;
end
go
