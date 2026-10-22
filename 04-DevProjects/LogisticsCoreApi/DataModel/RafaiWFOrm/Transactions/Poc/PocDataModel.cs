using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc
{
    public class LrEntity1
    {
        public LrHead1? lrHead { get; set; }
        public List<LrDetail1>? lrDetails { get; set; }
        public List<LrCharge1>? lrCharges { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lr_head;")]
    public class LrHead1 : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_id")]
        public string? LrId { get; set; }
        [DBColumn("creation_dt")]
        public DateTime? CreationDate { get; set; }
        [DBColumn("entry_date")]
        public DateTime? EntryDate { get; set; }
        [DBColumn("grand_total")]
        public Double? GrandTotal { get; set; }
        [DBColumn("lr_stationary_id")]
        public string? StationaryId { get; set; }
        [DBColumn("cust_lr_id")]
        public string? CustLrId { get; set; }
        [DBColumn("quatation_no")]
        public string? ContractId { get; set; }
        [DBColumn("invoice_value")]
        public Double? InvoiceValue { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNo { get; set; }
        [DBColumn("eway_bill_no")]
        public string? EwayBillNumber { get; set; }
        [DBColumn("reference_no")]
        public string? ReferenceNo { get; set; }
        [DBColumn("lr_total_qty")]
        public Double? TotalQty { get; set; }
        [DBColumn("lr_total_weight")]
        public Double? TotalWeight { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("challan_no")]
        public string? FranchiseChallanNo { get; set; }
        [DBColumn("challan_date")]
        public DateTime? FranchiseChallanDate { get; set; }
        [DBColumn("lr_franchise2bus_cust")]
        public ObjectReference? FranchiseAgent { get; set; }
        [DBColumn("foc")]
        public Double? Foc { get; set; }
        [DBColumn("esugamno")]
        public string? ESugamNo { get; set; }
        [DBColumn("is_cod")]
        public Boolean IsCod { get; set; }
        [DBColumn("cod_amount")]
        public Double? CodAmount { get; set; }
        [DBColumn("reporting_date")]
        public DateTime? ReportingDate { get; set; }
        [DBColumn("schedule_date")]
        public DateTime? ScheduleDate { get; set; }
        [DBColumn("cc_attach")]
        public Boolean CCAttach { get; set; }
        [DBColumn("is_pod_created")]
        public int IsPodCreated { get; set; }
        [DBColumn("isviewedinloadingsheet")]
        public int IsViewedInLoadingSheet { get; set; }
        [DBColumn("ser_tax")]
        public Double? ServiceTax { get; set; }
        [DBColumn("pvtremarks")]
        public string? PVTRemarks { get; set; }
        [DBColumn("innerqty")]
        public int InnerQty { get; set; }
        [DBColumn("airdet")]
        public string? AirDetails { get; set; }
        [DBColumn("self")]
        public Boolean Self { get; set; }
        [DBColumn("lr_head2challan")]
        public ObjectReference? ChallanId { get; set; }
        [DBColumn("lr_create2user")]
        public ObjectReference? UserCreated { get; set; }
        [DBColumn("lr_coll_typ2coll_typ")]
        public ObjectReference? CollectionType { get; set; }
        [DBColumn("lr_cor2bc_cust")]
        public ObjectReference? Consignor { get; set; }
        [DBColumn("lr_con2bc_cust")]
        public ObjectReference? Consignee { get; set; }
        [DBColumn("lr_billingparty2bc_cust")]
        public ObjectReference? BillingParty { get; set; }
        [DBColumn("lr_frm2branch")]
        public ObjectReference? FromBranch { get; set; }
        [DBColumn("lr_to2branch")]
        public ObjectReference? ToBranch { get; set; }
        [DBColumn("lr_del_area2area")]
        public ObjectReference? DeliveryArea { get; set; }
        [DBColumn("lr_delat_addres")]
        public string? DeliveryAreaDetails { get; set; }
        [DBColumn("lr_colled_at2area")]
        public ObjectReference? CollectionArea { get; set; }
        [DBColumn("lr_created_at2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("lr_chrg2chrg_tmpl")]
        public ObjectReference? ChargeTmpl { get; set; }
        [DBColumn("lr_taxed2tax_tmpl")]
        public ObjectReference? TaxTmpl { get; set; }
        [DBColumn("lr_vehicle_type2app_elm")]
        public ObjectReference? VehicleType { get; set; }
        [DBColumn("lr_del_typ2app_elm")]
        public ObjectReference? DeliveryType { get; set; }
        [DBColumn("lr_ops_status2app_elm")]
        public ObjectReference? OperationalStatus { get; set; }
        [DBColumn("lr_type2app_elm")]
        public ObjectReference? LrType { get; set; }
        [DBColumn("lr_current_br2site")]
        public ObjectReference? CurrentBranch { get; set; }
        [DBColumn("lr_payment_type2app_elm")]
        public ObjectReference? PaymentType { get; set; }
        [DBColumn("lr_created_for2account")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("lr_route2route_master")]
        public ObjectReference? Route { get; set; }
        [DBColumn("lr_billing_status2app_elm")]
        public ObjectReference? BillingStatus { get; set; }
        [DBColumn("lr_created2bus_dept")]
        public ObjectReference? CreatedForBusDept { get; set; }
        [DBColumn("lr_coll_status2app_elm")]
        public ObjectReference? CollectionStatus { get; set; }
        [DBColumn("lr_coll_addr2adderss")]
        public ObjectReference? CollectionAddress { get; set; }
        [DBColumn("lr_del_addr2address")]
        public ObjectReference? DeliveryAddress { get; set; }
        [DBColumn("lr_state2app_elm")]
        public ObjectReference? LrState { get; set; }
        [DBColumn("billing_station2branch")]
        public ObjectReference? BillingStationBranch { get; set; }
        [DBColumn("stax_applicable_to2app_elm")]
        public ObjectReference? ServiceTaxPayableBy { get; set; }
        [DBColumn("insurance_by2app_elm")]
        public ObjectReference? InsuranceBy { get; set; }
        [DBColumn("insured_by2app_elm")]
        public ObjectReference? InsuranceCompany { get; set; }
        [DBColumn("lr_cntct2contact")]
        public ObjectReference? Contact { get; set; }
        [DBColumn("lr_vehicle2vehicle")]
        public ObjectReference? VehicleNo { get; set; }
        [DBColumn("lr_payable2app_elm")]
        public ObjectReference? PayableBy { get; set; }
        [DBColumn("lr_gdn2branch")]
        public ObjectReference? GowdownBranch { get; set; }
        [DBColumn("lr_cc_type2app_elm")]
        public ObjectReference? CCType { get; set; }
        [DBColumn("lr_tocity")]
        public ObjectReference? ToDistrict { get; set; }
        [DBColumn("lr_city2city")]
        public ObjectReference? City { get; set; }
        [DBColumn("lr_reciptmode2app_elm")]
        public ObjectReference? ReceiptMode { get; set; }
        [DBColumn("lr_transmode2app_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("specail_instruction")]
        public ObjectReference? ModificationReason { get; set; }
        [DBColumn("isnonac_veh")]
        public string? IsNonAcVehicle { get; set; }
        [DBColumn("isac_veh")]
        public string? IsAcVehicle { get; set; }
        public string? DataKey { get; set; }
        [DBColumn("Directory")]
        public string? Directory { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lr_details;")]
    public class LrDetail1 : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_details2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("item_rate")]
        public Double? ItemRate { get; set; }
        public Double? ContractRate { get; set; }
        [DBColumn("item_qty")]
        public Double? ItemQty { get; set; }
        [DBColumn("item_act_wt")]
        public Double? ItemActualWeight { get; set; }
        [DBColumn("item_charged_wt")]
        public Double? ItemChargedWeight { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNo { get; set; }
        [DBColumn("invoice_amt")]
        public Double? InvoiceAmount { get; set; }
        [DBColumn("distance")]
        public Double? Distance { get; set; }
        [DBColumn("item_length")]
        public Double? ItemLength { get; set; }
        [DBColumn("item_height")]
        public Double? ItemHeight { get; set; }
        [DBColumn("item_width")]
        public Double? ItemWidth { get; set; }
        [DBColumn("lr_consgmt_charges")]
        public int ConsgmtCharges { get; set; }
        [DBColumn("cntr_coll_chrg")]
        public int CollectionCharges { get; set; }
        [DBColumn("cntr_delv_chrg")]
        public int DeliveryCharges { get; set; }
        [DBColumn("cntr_godwn_chrg")]
        public int GodownCharges { get; set; }
        [DBColumn("lr_items2app_elm")]
        public ObjectReference? ItemType { get; set; }
        [DBColumn("item_desc")]
        public string? ItemDescription { get; set; }
        [DBColumn("lr_pkg_type2app_elm")]
        public ObjectReference? PackingType { get; set; }
        [DBColumn("lr_gen_units2app_elm")]
        public ObjectReference? GeneralUnits { get; set; }
        [DBColumn("invoicedate")]
        public string? InvoiceDate { get; set; }
        [DBColumn("partno")]
        public string? PartNo { get; set; }
        [DBColumn("pieces")]
        public string? Pieces { get; set; }
        [DBColumn("edi_no")]
        public string? EdiNo { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("eway_bill_no")]
        public string? EwayBillNo { get; set; }
        [DBColumn("job_no")]
        public string? JobNo { get; set; }
        [DBColumn("hawb_no")]
        public string? HawbNo { get; set; }
        [DBColumn("be_no")]
        public string? BeNo { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lr_charges;")]
    public class LrCharge1 : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_chrg_item2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("lr_chrg_hd2chrg_hd")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("lr_chrg_bp2app_elm")]
        public ObjectReference? ChargeBusinessProcess { get; set; }
        [DBColumn("billed_rowid")]
        public int BilledRowId { get; set; }
        [DBColumn("lr_chrg_challan2challen")]
        public int ChallanRowId { get; set; }
        [DBColumn("paid_status")]
        public int PaidStatusRowId { get; set; }
        [DBColumn("lr_chrg_bp_owner2branch")]
        public ObjectReference? BusinessProcessOwner { get; set; }
        public string? ChargeCode { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_branch; row-id-seqname: seq_branch;")]
    public class Branch : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch_id")]
        public string? BranchId { get; set; }
        [DBColumn("branch_name")]
        public string? BranchName { get; set; }
        [DBColumn("note")]
        public string? Note { get; set; }
        [DBColumn("branch2bus_acc")]
        public ObjectReference? BusinessAccount { get; set; }
        [DBColumn("br_primary_add2address")]
        public ObjectReference? PrimaryAddress { get; set; }
        [DBColumn("branch_type2app_elm")]
        public ObjectReference? BranchType { get; set; }
        [DBColumn("branch_status2app_elm")]
        public ObjectReference? BranchStatus { get; set; }
        [DBColumn("isgstverificationrequired")]
        public Boolean? IsGstVerificationRequired { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdateDate { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_app_list; row-id-seqname: seq_app_list;")]
    public class AppList : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("name")]
        public string? Name { get; set; }
        [DBColumn("list_ref")]
        public string? ListReference { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }
    }
}
