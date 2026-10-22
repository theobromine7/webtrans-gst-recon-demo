using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.EmployeeMaster;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;



namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster
{
    public class partyEntity
    {
        public PartyMasterModel partyMaster { get; set; }
        public List<SalesExecutive> salesexecutive { get; set; }
        public List<PartyAddress> partyAddress { get; set; }
        public List<BusCustDept> busCustDept { get; set; }
        public List<PartyBelongsToCust> partyBelongsToCusts { get; set; }
        public List<Holiday> holiday { get; set; }
        public List<Contact> contact { get; set; }
        public List<BillingCycle> billingcycle { get; set; }
        public List<WeeklyOff> weeklyoff { get; set; }
        public List<PartyDocuments> partyDocuments { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_bus_cust; row-id-seqname: seq_bus_cust; update-ignore:CreateDate,CreatedBy,CreatedIP;insert-ignore:updatedDate,updatedBy,updatedIP;")]

    public class PartyMasterModel : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("cust_name")]
        public string? CustName { get; set; }
        [DBColumn("route_name")]
        public string? Route { get; set; }
        [DBColumn("is_email")]
        public bool? IsEmail { get; set; } = false;
        [DBColumn("is_whatsapp")]
        public bool? IsWhatsapp { get; set; } = false;
        [DBColumn("IsExemptgst")]
        public bool? IsExemptGst { get; set; } = false;
        [DBColumn("party_code")]
        public string? PartyCode { get; set; }
        [DBColumn("bus_cust_id")]
        public string? CustId { get; set; }
        [DBColumn("note")]
        public string? Note { get; set; }
        [DBColumn("txp_type")]
        public string? TaxType { get; set; }
        [DBColumn("web_address")]
        public string? WebAddress { get; set; }
        [DBColumn("user_def_id")]
        public string? UserDefId { get; set; }
        [DBColumn("docpath")]
        public string? DocPath { get; set; }
        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }
        [DBColumn("svc_tax_no")]
        public string? SvcTaxNo { get; set; }
        [DBColumn("tan")]
        public string? Tan { get; set; }
        [DBColumn("pan")]
        public string? Pan { get; set; }
        [DBColumn("phone_nos")]
        public string? PhoneNo { get; set; }
        [DBColumn("cell_no")]
        public string? CellNo { get; set; }
        [DBColumn("email_id")]
        public string? EmailId { get; set; }
        [DBColumn("credit_period")]
        public int? CreditPeriod { get; set; }
        [DBColumn("mgmt_mail_id")]
        public string? MgmtMailId { get; set; }
        [DBColumn("credit_amount")]
        public double? CreditAmount { get; set; }
        [DBColumn("is_sbp")]
        public bool IsSbp { get; set; }
        [DBColumn("is_superparty")]
        public bool IsSuperParty { get; set; }
        //[DBColumn("is_credit_allowed")]
        //public bool IsCreditAllowed { get; set; }
        [DBColumn("is_automail")]
        public bool IsAutomail { get; set; }
        [DBColumn("is_sms")]
        public bool IsSms { get; set; } = false;
        [DBColumn("ref_name")]
        public string? RefName { get; set; }

        [DBColumn("bc_billing2address")]
        public ObjectReference? BillingAddress { get; set; }
        [DBColumn("custentity2app_list_elm")]
        public ObjectReference? CustEntityType { get; set; }
        [DBColumn("address2region")]
        public ObjectReference? Region { get; set; }

        [DBColumn("address2city")]
        public ObjectReference? City { get; set; }
        [DBColumn("address2state")]
        public ObjectReference? AddressState { get; set; }

        [DBColumn("address2country")]
        public ObjectReference? AddressCountry { get; set; }

        [DBColumn("address2area")]
        public ObjectReference? Area { get; set; }
        [DBColumn("line1")]
        public string? Line1 { get; set; }
        [DBColumn("line2")]
        public string? Line2 { get; set; }

        [DBColumn("address2district")]
        public ObjectReference? AddressDistrict { get; set; }
        [DBColumn("isshippingaddress")]
        public bool? IsShippingAddress { get; set; } = false;
        [DBColumn("bc_type2app_elm")]
        public ObjectReference? BcType { get; set; }
        [DBColumn("bc_status2app_elm")]
        public ObjectReference? BcStatus { get; set; }
        [DBColumn("cust_belongs2bus_ac")]
        public ObjectReference? CustBusAcc { get; set; }
        [DBColumn("stax_app_to2app_elm")]
        public ObjectReference? STaxApp { get; set; }
        [DBColumn("sbillingparty2bus_cust")]
        public ObjectReference? SbillingParty { get; set; }
        [DBColumn("bus_cust_sales_exe2contact")]
        public ObjectReference? BusCustSales { get; set; }
        [DBColumn("bus_cust_insurance_by2app_elm")]
        public ObjectReference? BusCustInsurance { get; set; }
        [DBColumn("cntr_exe2type")]
        public ObjectReference? CntrExeType { get; set; }
        [DBColumn("iscreditallowed")]
        public bool IsCreditAllowed { get; set; }
        [DBColumn("cash_on_sale")]
        public int? CashOnSale { get; set; }
        [DBColumn("is_contract")]
        public bool IsContract { get; set; } = false;
        [DBColumn("bus_cust_ledger2ledgers")]
        public ObjectReference? BusCustLedger { get; set; }
        [DBColumn("cft")]
        public double? Cft { get; set; }
        [DBColumn("billing_station2branch")]
        public ObjectReference? BillingStationBranch { get; set; }
        [DBColumn("contract2app_list")]
        public ObjectReference? ContractType { get; set; }
        [DBColumn("currency2app_list")]
        public ObjectReference? Currency { get; set; }
        [DBColumn("bill_cycle_days")]
        public double? BillCycleDays { get; set; }
        [DBColumn("bill_st_dt")]
        public string? BillStDt { get; set; }
        [DBColumn("paymentterms")]
        public string? PaymentTerms { get; set; }
        [DBColumn("cntr_aply_lr_wise")]
        public int? CntrApplyLrWise { get; set; }
        [DBColumn("cntr_aply_lr_itemwise")]
        public int? CntrApplyLrItemWise { get; set; }
        [DBColumn("is_hamali")]
        public int? IsHamali { get; set; }
        [DBColumn("bc_recoverybranch2branch")]
        public ObjectReference? BcRecoveryBranch { get; set; }
        [DBColumn("ackno_required")]
        public int? AcknoRequired { get; set; }
        [DBColumn("bus_cus_deliveryat2aap_list_elm")]
        public ObjectReference? BusCustDelivery { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updateDate")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("bus_cust_franchiselnk2branch")]
        public ObjectReference? BusCustFranchiselnk { get; set; }
        [DBColumn("bus_cust_belongs2branch")]
        public ObjectReference? BusCustBranch { get; set; }
        [DBColumn("bus_cust_industry2app_list_elm")]
        public ObjectReference? BusCustIndustry { get; set; }
        [DBColumn("is_pdfmail")]
        public bool IsPdfMail { get; set; }
        [DBColumn("is_pdfmailid")]
        public bool IsPdfMailId { get; set; }
        [DBColumn("is_oda")]
        public bool IsOda { get; set; }
        [DBColumn("is_logistics")]
        public bool IsLogistics { get; set; }
        [DBColumn("bus_cust_rout2rout_mst")]
        public ObjectReference? BusCustRout { get; set; }
        [DBColumn("is_deduct")]
        public bool IsDeduct { get; set; }
        [DBColumn("is_applycontract_innerqty")]
        public bool IsApplyContractInner { get; set; }
        [DBColumn("deduct_amt")]
        public double? DeductAmt { get; set; }
        [DBColumn("billing_cust2bus_cust")]
        public ObjectReference? BillingCust { get; set; }
        [DBColumn("cntr_rate_inner_qty")]
        public double? CntrRateInnerQty { get; set; }
        [DBColumn("billing_party_gst_no")]
        public string? BillingPartyGstNo { get; set; }
        [DBColumn("fov")]
        public double? Fov { get; set; }
        [DBColumn("fuel_chrg_wise")]
        public int? FuelChrgWise { get; set; }
        [DBColumn("bus_cust_utility2app_elm")]
        public ObjectReference? BusCustUtility { get; set; }
        [DBColumn("isallowallbranch")]
        public int? IsAllowAllBranch { get; set; }
        [DBColumn("isAllowCcType")]
        public bool IsCCType { get; set; }
        [DBColumn("bill_report_path")]
        public string? BillReportPath { get; set; }

        [DBColumn("is_gst_applicable")]
        public bool IsGstApplicable { get; set; }
        [DBColumn("ismodern")]
        public bool IsModern { get; set; }
        [DBColumn("isgeneral")]
        public bool IsGeneral { get; set; }
        [DBColumn("lock_days")]
        public int? LockDays { get; set; }
        [DBColumn("IsPayByCredit")]
        public bool IsPayByCredit { get; set; }
        [DBColumn("weight_round")]
        public int? WeightRound { get; set; }
        [DBColumn("single_bill")]
        public int? SingleBill { get; set; }
        [DBColumn("bd_cust2contact")]
        public ObjectReference? BdCust { get; set; }
        [DBColumn("coll_agent2contact")]
        public ObjectReference? CollAgent { get; set; }
        [DBColumn("tds_allow")]
        public bool TdsAllow { get; set; }
        [DBColumn("tds_percentage")]
        public double? TdsPercentage { get; set; }
        [DBColumn("buss_type2app_list_elm")]
        public ObjectReference? BusType { get; set; }
        [DBColumn("bus_cust2region")]
        public ObjectReference? BusCustRegion { get; set; }
        [DBColumn("bank2app_list_elm")]
        public ObjectReference? BankName { get; set; }
        [DBColumn("latitude")]
        public string? Latitude { get; set; }
        [DBColumn("account_no")]
        public string? BankAccNo { get; set; }
        [DBColumn("ifsc_code")]
        public string? IFSCCode { get; set; }
        [DBColumn("longitude")]
        public string? Longitude { get; set; }
        [DBColumn("contact_person_name")]
        public string? ContactPersonName { get; set; }
        [DBColumn("cat_vendor_code")]
        public string? CatVendorCode { get; set; }
        [DBColumn("bus_cust2zone")]
        public ObjectReference? BusCustZone { get; set; }
        [DBColumn("Cluster2app_list_elm")]
        public ObjectReference? Cluster { get; set; }

        [DBColumn("other_charge_remark")]
        public string? OtherChargeRemarks { get; set; }

        [DBColumn("party_belongsto_customer")]
        public ObjectReference? PartyBelongsToCustomer { get; set; }

        [DBColumn("party2local_route")]
        public ObjectReference? LocalRoute { get; set; }

        [DBColumn("createdBy")]
        public int? CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public int? UpdatedBy { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }
        [DBColumn("billing_name")]
        public string? BillingName { get; set; }
        [DBColumn("is_pod_req")]
        public int IsPodReq { get; set; } = 0;

        [DBColumn("podnotrequired")]
        public bool? PodNotRequired { get; set; } = false;
    }

    [ObjectInfo(@"db-object: tbl_address; row-id-seqname: seq_address;")]


    public class PartyAddress : BaseDataObject

    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("address2bus_cust")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("line1")]
        public string? Line1 { get; set; }

        [DBColumn("line2")]
        public string? Line2 { get; set; }

        [DBColumn("pincode")]
        public string? Pincode { get; set; }

        [DBColumn("address2state")]
        public ObjectReference? AddressStateId { get; set; }

        [DBColumn("address2country")]
        public ObjectReference? AddressCountryId { get; set; }

        [DBColumn("address2area")]
        public ObjectReference? AddressAreaId { get; set; }

        [DBColumn("address2district")]
        public ObjectReference? AddressDistrictId { get; set; }

        [DBColumn("active")]
        public string? Active { get; set; }

        [DBColumn("address2region")]
        public ObjectReference? RegionId { get; set; }

        [DBColumn("address2city")]
        public ObjectReference? CityId { get; set; }
        [DBColumn("alias")]
        public string? Alias { get; set; }
        [DBColumn("isprimary")]
        public bool? IsPrimary { get; set; }
        [DBColumn("isbilling")]
        public bool? IsBilling { get; set; } = false;
        [DBColumn("gst_no")]
        public string GstCustWise { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_bus_cust_dept; row-id-seqname: seq_bus_cust_dept;")]
    public class BusCustDept : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }

        [DBColumn("party2bus_cust")]
        public int? ParentRowId { get; set; } = -1;


        [DBColumn("dept2bus_dept")]
        public ObjectReference? DeptToBusDeptId { get; set; }


    }

    [ObjectInfo(@"db-object: tbl_party_belongs_cust; row-id-seqname: seq_party_belongs_cust;")]
    public class PartyBelongsToCust : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("party2bus_cust")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("cust2bus_cust")]
        public ObjectReference? PartyBelongsToMultiCust { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_bus_cust_sales_executive; row-id-seqname: seq_salesexecutive;")]
    public class SalesExecutive : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }
        [DBColumn("salesexecutive2bus_cust")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("party2employee_master")]
        public ObjectReference? EmployeeName { get; set; } 

        [DBColumn("from_date")]
        public DateTime? FromDate { get; set; }
        [DBColumn("to_date")]
        public DateTime? ToDate { get; set; }
        [DBColumn("incentive")]
        public Double? Incentive { get; set; }
        [DBColumn("createdBy")]
        public int? CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public int? UpdatedBy { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updateDate")]
        public DateTime? UpdateDate { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_holiday; row-id-seqname: seq_holiday;")]
    public class Holiday : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }
        [DBColumn("party2bus_cust")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("Name")]
        public string? name { get; set; }

        [DBColumn("DATE")]
        public DateTime? Date { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_CONTACT; row-id-seqname: seq_contact;")]
    public class Contact : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }
        [DBColumn("contact_primary2bus_cust")]
        public int? ParentRowId { get; set; } = -1;
        [DBColumn("fname")]
        public string? Name { get; set; }
        [DBColumn("email_id")]
        public string? Email { get; set; }
        [DBColumn("contact_role2app_elm")]
        public ObjectReference? Role { get; set; }
        [DBColumn("cellno")]
        public string? PhoneNo { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_bus_cust_billing_cycle; row-id-seqname: seq_billing_cycle;")]
    public class BillingCycle : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }
        [DBColumn("party2bus_cust")]
        public int? ParentRowId { get; set; } = -1;
        [DBColumn("day_of_the_month")]
        public int? DayOfTheMonth { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_weekly_off; row-id-seqname: seq_weekly_off;")]
    public class WeeklyOff : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; }
        [DBColumn("party2bus_cust")]
        public int? ParentRowId { get; set; } = -1;
        [DBColumn("day")]
        public string? Day { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_party_documents; row-id-seqname: seq_party_documents;")]
    public class PartyDocuments : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("documents2party")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("doctype2applist")]
        public ObjectReference? DocType2AppList { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }
        [DBColumn("actual_file_name")]
        public string? ActualFileName { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("doc_no")]
        public string? DocNo { get; set; }
        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }
    }
}
