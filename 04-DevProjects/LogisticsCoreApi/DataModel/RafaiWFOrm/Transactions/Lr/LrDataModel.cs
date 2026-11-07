using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Lr
{
    public class LrEntity
    {
        public LrHead lrHead { get; set; }
        public List<LrDetail>? lrDetails { get; set; }
        public List<LrCharge>? lrCharges { get; set; }
    }

    // TransportMode removed from update-ignore so edits to the Transport Mode dropdown
    // (lr_transmode2app_elm) persist on UPDATE; previously it saved only on insert and
    // came back blank whenever a CN was re-edited.
    [ObjectInfo(@"db-object: tbl_lr_head;  row-id-seqname: seq_lr_head; update-ignore: LrId, AirDetails;")]
    public class LrHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_head2fleet_lhs_head")]
        public int LhsHeadRowId { get; set; }
        [DBColumn("lr_id")]
        public string? LrId { get; set; }
        [DBColumn("creation_dt")]
        public DateTime? CreationDate { get; set; }
        [DBColumn("entry_date")]
        public DateTime? EntryDate { get; set; }
        [DBColumn("grand_total")]
        public Double? GrandTotal { get; set; }
        [DBColumn("iscnManual")]
        public Boolean IsManualCN { get; set; } = false;
        [DBColumn("IsFromApp")]
        public int? IsFromApp { get; set; }
        [DBColumn("lr_stationary_id")]
        public string? StationaryId { get; set; }
        [DBColumn("cust_lr_id")]
        public string? CustLrId { get; set; }
        [DBColumn("quatation_no")]
        public string? ContractId { get; set; }
        [DBColumn("invoice_value")]
        public Double? InvoiceValue { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNumber { get; set; }
        [DBColumn("lr_total_qty")]
        public Double? TotalQty { get; set; }
        [DBColumn("lr_total_weight")]
        public Double? TotalWeight { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("reference_no")]
        public string? ManualCnId { get; set; }
        [DBColumn("franchise_ref_no")]
        public string? FranchiseRefNo { get; set; }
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
        public int IsCod { get; set; }
        [DBColumn("cod_amount")]
        public Double? CodAmount { get; set; }
        [DBColumn("reporting_date")]
        public DateTime? ReportingDate { get; set; }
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
        [DBColumn("is_freegc")]
        public Boolean IsFreeGc { get; set; } = false;
        [DBColumn("is_reverse_gc")]
        public Boolean IsReverseGc { get; set; } = false;
        [DBColumn("eway_bill_no")]
        public string? EwayBillNumber { get; set; }
        [DBColumn("is_ewayno_exempted")]
        public Boolean IsEwayNoExempted { get; set; }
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
        [DBColumn("consignor_name")]
        public string? ConsignorName { get; set; }
        [DBColumn("consignee_name")]
        public string? ConsigneeName { get; set; }
        [DBColumn("lr_billingparty2bc_cust")]
        public ObjectReference? BillingParty { get; set; }
        [DBColumn("billing_party_gst_no")]
        public string? BillingPartyGSTNo { get; set; }
        [DBColumn("lr_frm2branch")]
        public ObjectReference? FromBranch { get; set; }
        //public int FromBranchStateRowId { get; set; }
        [DBColumn("lr_to2branch")]
        public ObjectReference? ToBranch { get; set; }
        [DBColumn("lr_freightupto2branch")]
        public ObjectReference? FreightUpToBranch { get; set; }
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
        [DBColumn("lr_payment_mode2app_elm")]
        public ObjectReference? ModeOfPayment { get; set; }
        [DBColumn("lr_risk_type2app_elm")]
        public ObjectReference? RiskType { get; set; }
        [DBColumn("GSTNoStatus2app_elm")]
        public ObjectReference? GSTNoStatus { get; set; }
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
        public ObjectReference? ToCity { get; set; }
        [DBColumn("lr_city2city")]
        public ObjectReference? City { get; set; }
        [DBColumn("lr_reciptmode2app_elm")]
        public ObjectReference? ReceiptMode { get; set; }
        [DBColumn("lr_transmode2app_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("Directory")]
        public string? Directory { get; set; }
        [DBColumn("specail_instruction")]
        public ObjectReference? ModificationReason { get; set; }
        [DBColumn("ConsignorMobileNo")]
        public string? ConsignorMobile { get; set; }
        [DBColumn("consignor_gst_no")]
        public string? ConsignorGstNo { get; set; }
        [DBColumn("ConsigneeMobileNo")]
        public string? ConsigneeMobile { get; set; }
        [DBColumn("consignee_gst_no")]
        public string? ConsigneeGstNo { get; set; }
        [DBColumn("gender")]
        public int gender { get; set; }
        [DBColumn("firstName")]
        public string? firstName { get; set; }
        [DBColumn("lastName")]
        public string? lastName { get; set; }
        [DBColumn("mobileNo")]
        public string? mobileNo { get; set; }
        [DBColumn("emailAddr")]
        public string? emailAddr { get; set; }
        [DBColumn("fromAddr")]
        public string? fromAddr { get; set; }
        [DBColumn("fromlandmark")]
        public string? fromlandmark { get; set; }
        [DBColumn("toAddr")]
        public string? toAddr { get; set; }
        [DBColumn("tolandmark")]
        public string? tolandmark { get; set; }
        [DBColumn("tomobile_no")]
        public string? tomobile_no { get; set; }
        [DBColumn("declaration")]
        public string? declaration { get; set; }
        [DBColumn("packingSlip")]
        public string? packingSlip { get; set; }
        [DBColumn("gst_amt")]
        public Double? gst_amt { get; set; }
        [DBColumn("booking_category")]
        public string? booking_category { get; set; }
        [DBColumn("receiver_name")]
        public string? receiver_name { get; set; }
        [DBColumn("EwayBill_Response")]
        public string? EwayBillResponse { get; set; }
        [DBColumn("IsFreightUpToBranch")]
        public Boolean IsFreightUpToBranch { get; set; }
        [DBColumn("IsLTTL")]
        public Boolean IsLTTL { get; set; }
        [DBColumn("IsPrintWtoutChrg")]
        public Boolean IsPrintWtoutChrg { get; set; }
        [DBColumn("App_Booking")]
        public string? App_Booking { get; set; }
        [DBColumn("ReturnGCRowId")]
        public int ReturnGCRowId { get; set; }
        [DBColumn("local_tempo_no")]
        public String? LocalTempoNo { get; set; }
        [DBColumn("TempoCellNo")]
        public String? TempoCellNo { get; set; }
        [DBColumn("chequeNo")]
        public String? ChequeNo { get; set; }
        [DBColumn("cheque_dt")]
        public DateTime? ChequeDate { get; set; }
        [DBColumn("lr_bank2ledger")]
        public ObjectReference? BankName { get; set; }
        [DBColumn("TransactionID")]
        public String? TransactionID { get; set; }
        [DBColumn("TDSPercentage")]
        public Double? TDSPercentage { get; set; }
        [DBColumn("OtherChargeDesc")]
        public string? OtherChargeDesc { get; set; }
        [DBColumn("PolicyValidupToDate")]
        public DateTime? PolicyValidupToDate { get; set; }
        [DBColumn("PolicyNo")]
        public string? PolicyNo { get; set; }
        [DBColumn("indentid2Indent_Head")]
        public int IndentRowId { get; set; }
        [DBColumn("pod_station")]
        public ObjectReference pod_station { get; set; }
        [DBColumn("location2location")]
        public ObjectReference Location { get; set; }
        [DBColumn("business_unit2business_unit")]
        public ObjectReference BusinessUnit { get; set; }
        [DBColumn("cargo_ready_date")]
        public DateTime? CargoReadyDate { get; set; }
        [DBColumn("transporter2bus_cust")]
        public ObjectReference Transporter { get; set; }
        [DBColumn("tarrif_type2App_elm")]
        public ObjectReference? TarrifType { get; set; }
        [DBColumn("movement_type2App_elm")]
        public ObjectReference MovementType { get; set; }
        [DBColumn("expected_collection_date")]
        public DateTime? ExpectedCollectionDate { get; set; }
        [DBColumn("customer2bus_cust")]
        public ObjectReference Customer { get; set; }
        [DBColumn("threepl2bus_cust")]
        public ObjectReference ThreePL { get; set; }
        [DBColumn("distance")]
        public double Distance { get; set; }
        [DBColumn("is_express")]
        public bool IsExpress { get; set; }

        [DBColumn("is_express_transporter")]
        public bool IsExpressTransporter { get; set; }
        [DBColumn("buyer2contact")]
        public ObjectReference Buyer { get; set; }
        [DBColumn("revised_schedule_date")]
        public DateTime? RevisedScheduleDate { get; set; }
        [DBColumn("other_charge_remark")]
        public string? OtherChargeRemark { get; set; }
        [DBColumn("Cancel_Remark")]
        public string Cancel_Remark { get; set; }

        [DBColumn("TotalActual_CBM")]
        public float? TotalActualCBM { get; set; } = 0.0f;
        [DBColumn("driver_name")]
        public string? DriverName { get; set; }
        [DBColumn("driver_contact")]
        public string? DriverCellNo { get; set; }
        [DBColumn("createdDate")]
        public DateTime? createdDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("createdBy")]
        public ObjectReference createdBy { get; set; }
        [DBColumn("updatedBy")]
        public ObjectReference updatedBy { get; set; }

        [DBColumn("inward_id2inward_head")]
        public int InwardId { get; set; }
        public Boolean DirectPrint { get; set; }
        public sbyte ContractExecuteStage { get; set; }
        public Boolean IsLrEntryEditable { get; set; }
        public Boolean IsLrEntryPrintable { get; set; }
        public Boolean IsGdmPrepared { get; set; }
        public Boolean IsChallanPrepared { get; set; }
        public Boolean IsWalkinConsignor { get; set; }
        public Boolean IsWalkinConsignee { get; set; }

        public string? IndentNo { get; set; }



        /*
			[DBColumn("lr_total_charged_weight")]
			public Double? TotalChargedWeight { get; set; }

			[DBColumn("CustDiv2PartyDiv")]
			public ObjectReference? CustDivision { get; set; }
			  
			[DBColumn("lr_PrimaryNo")]
			public string? PrimaryNo { get; set; }		  
            [DBColumn("doc_approval_status2app_elm")]
            public ObjectReference? AuthorizationStatus { get; set; }

            [DBColumn("cn_type2app_elm")]
            public ObjectReference? CnType { get; set; }

            [DBColumn("cn_category2app_elm")]
            public ObjectReference? CnCategory { get; set; }

            [DBColumn("holdconsignment_flag2app_elm")]
            public ObjectReference? HoldConsignmentFlag { get; set; }

            [DBColumn("Hold_Consignment_At")]
            public ObjectReference? HoldConsignmentAt { get; set; }

            [DBColumn("godown2branch")]
            public ObjectReference? GodownBranch { get; set; }

            [DBColumn("LrDistance")]
            public Double? LrDistance { get; set; }

            [DBColumn("origin")]
            public string? Origin { get; set; }
            [DBColumn("destination")]
            public string? Destination { get; set; }
        */
        public LrHead()
        {
            DirectPrint = true;
            ContractExecuteStage = -1;
            IsLrEntryEditable = true;
            IsLrEntryPrintable = true;
            IsGdmPrepared = false;
            IsChallanPrepared = false;
            IsWalkinConsignor = false;
            IsWalkinConsignee = false;
        }
    }

    [ObjectInfo(@"db-object: tbl_lr_charges; row-id-dblib-object: lr_charges;")]
    public class LrCharge : BaseDataObject
    {
        public int ChargeIndexNo { get; set; }
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_chrg_item2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("lr_charges2fleet_lhs_head")]
        public int FleetLhsHeadRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("lr_chrg_hd2chrg_hd")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("lr_chrg_bp2app_elm")]
        public ObjectReference? ChargeBusinessProcess { get; set; }
        [DBColumn("billed_rowid")]
        public int BilledRowId { get; set; }
        [DBColumn("lr_chrg_bp_owner2branch")]
        public ObjectReference? BusinessProcessOwner { get; set; }
        public string ChargeCode { get; set; }
        [DBColumn("createdDate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate { get; set; }
        public Boolean IsDedChrg { get; set; }
        [DBColumn("lr_chrg_Owner_bp2app_elm")]
        public ObjectReference? ChargeOwnerBusinessProcess { get; set; }
        [DBColumn("lr_against_bp2app_elm")]
        public ObjectReference? BusProcessName { get; set; }
        [DBColumn("Chrg_Updatedate")]
        public DateTime? Chrg_Updatedate { get; set; }


        public LrCharge()
        {
            BilledRowId = 0;
        }
    }

    [ObjectInfo(@"db-object: tbl_lr_details; row-id-dblib-object: lr_details; row-id-seqname: seq_lr_det;")]
    public class LrDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_details2lr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("item_desc")]
        public string? ItemDescription { get; set; }
        [DBColumn("item_qty")]
        public Double? ItemQty { get; set; }
        [DBColumn("item_act_wt")]
        public Double? ItemActualWeight { get; set; }
        [DBColumn("item_charged_wt")]
        public Double? ItemChargedWeight { get; set; }
        [DBColumn("distance")]
        public Double? ItemDistance { get; set; }
        [DBColumn("item_length")]
        public Double? ItemLength { get; set; }
        [DBColumn("item_height")]
        public Double? ItemHeight { get; set; }
        [DBColumn("item_width")]
        public Double? ItemWidth { get; set; }
        [DBColumn("lr_items2app_elm")]
        public ObjectReference? ItemType { get; set; }
        [DBColumn("item_rate")]
        public Double? ItemRate { get; set; }
        [DBColumn("lr_pkg_type2app_elm")]
        public ObjectReference? PackingType { get; set; }
        [DBColumn("lr_gen_units2app_elm")]
        public ObjectReference? GeneralUnits { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNo { get; set; }
        [DBColumn("volumetric_weight")]
        public string? VolumetricWeight { get; set; }
        [DBColumn("invoice_amt")]
        public Double? InvoiceAmount { get; set; }
        [DBColumn("eway_bill_no")]
        public string? EwayBillNumber { get; set; }
        [DBColumn("job_no")]
        public string JobNo { get; set; }
        [DBColumn("hawb_no")]
        public string HawbNo { get; set; }
        [DBColumn("be_no")]
        public string BeNo { get; set; }
        [DBColumn("item2itemmaster")]
        public ObjectReference Part { get; set; }
        [DBColumn("eway_bill_date")]
        public DateTime? EwayBillDate { get; set; }
        [DBColumn("eway_bill_validupto")]
        public DateTime? EwayBillValidupto { get; set; }
        [DBColumn("Actual_CBM")]
        public Double? ActualCBM { get; set; }
        [DBColumn("po_no")]
        public string PoNo { get; set; }

        [DBColumn("partno")]
        public string partno { get; set; }
    }

    public class LrDetailForSettlementApplyContract : BaseDataObject
    {
        [DBColumn("lr_head_row_id")]
        public int LrHeadRowId { get; set; }
        [DBColumn("lr_dtl_row_id")]
        public int LrDetailRowId { get; set; }
        [DBColumn("lr_con2bc_cust")]
        public int ConsigneeRowId { get; set; }
        [DBColumn("dtl_line_no")]
        public int LrDetailLineNo { get; set; }
        [DBColumn("item_qty")]
        public Double? ItemQty { get; set; }
        [DBColumn("item_act_wt")]
        public Double? ItemActualWeight { get; set; }
        [DBColumn("item_charged_wt")]
        public Double? ItemChargedWeight { get; set; }
        [DBColumn("lr_items2app_elm")]
        public ObjectReference? ItemType { get; set; }
        [DBColumn("lr_pkg_type2app_elm")]
        public ObjectReference? PackingType { get; set; }
        [DBColumn("lr_gen_units2app_elm")]
        public ObjectReference? GeneralUnits { get; set; }
    }
}
