using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.HsnMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.BranchMaster
{
    public class BranchEntity : BaseDataObject
    {
        public List<BranchAddress> branchAddress { get; set; }
        public BranchHead? branchHead { get; set; }
        public List<BusinessDepartments> businessdepartments { get; set; }
        public List<MultiArea> multiarea { get; set; }

        public List<BookingAgent> bookingagent { get; set; }
        public List<DeliveryAgent> deliveryagent { get; set; }
        public List<BranchTarget> branchTarget { get; set; }



    }

    [ObjectInfo(@"db-object: TBL_BRANCH; row-id-seqname: seq_branch; update-ignore: ParentRowId")]
    public class BranchHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("br_primary_add2address")]
        public int ParentRowId { get; set; }
        [DBColumn("branch_id")]
        public string? BranchId { get; set; }
        [DBColumn("branch_name")]
        public string? BranchName { get; set; }
        [DBColumn("branch2bus_acc")]
        public ObjectReference? CompanyName { get; set; }
        [DBColumn("branch_type2app_elm")]
        public ObjectReference? Type { get; set; }
        [DBColumn("rep_branch2branch")]
        public ObjectReference? ControllingBranch { get; set; }
        [DBColumn("agency2bus_cust")]
        public ObjectReference? BookingAgent { get; set; }  
        [DBColumn("delivery_agency2bus_cust")]
        public ObjectReference? DeliveryAgent { get; set; }
        [DBColumn("branch_region2region")]
        public ObjectReference? BranchRegion { get; set; }      
        [DBColumn("branch_status2app_elm")]
        public ObjectReference? BranchStatus { get; set; }
        [DBColumn("note")]
        public string? Note { get; set; }
        [DBColumn("branches2ledgers")]
        public ObjectReference? LinkLedger { get; set; }

        [DBColumn("branches2ledgersBank")]
        public ObjectReference? LinkLedgerBank { get; set; }
        [DBColumn("hub_status")]
        public bool HubStatus { get; set; }      
        [DBColumn("booking_phone_no")]
        public string? BookingPhoneNo { get; set; }
        [DBColumn("delivery_phone_no")]
        public string? DeliveryPhoneNo { get; set; }
        [DBColumn("email_id")]
        public string? EmailId { get; set; }      
        [DBColumn("hubontime")]
        public int? HubOnTime { get; set; }
        [DBColumn("odakm")]
        public int? OdaKm { get; set; }
        [DBColumn("odaweigth")]
        public int? OdaWeight { get; set; }   
        [DBColumn("fm_branch2branch")]
        public ObjectReference? FmMainBranch { get; set; }
        [DBColumn("saleodakm")]
        public int? SaleOdakm { get; set; }
        [DBColumn("saleodaweight")]
        public int? SaleOdaWeight { get; set; }   
        [DBColumn("pos_id")]
        public string? PosId { get; set; } 
        [DBColumn("booking_agencyper")]
        public double? BookingAgencyPer { get; set; }
        [DBColumn("delivery_agencyper")]
        public double? DeliveryAgencyPer { get; set; }
        [DBColumn("isfmbranch")]
        public bool IsFmBranch { get; set; }
        //[DBColumn("printflg")]
        //public bool LaserPrint { get; set; }
        [DBColumn("franchiselock")]
        public bool FranchiseLock { get; set; }
        [DBColumn("is_online_print")]
        public bool IsOnlinePrint { get; set; }
        [DBColumn("offline")]
        public bool Offline { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdateDate { get; set; }

        [DBColumn("created_by")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("updated_by")]
        public ObjectReference? UpdatedBy { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_ADDRESS; row-id-seqname: seq_ADDRESS; update-ignore: RowId")]

    public class BranchAddress : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("line1")]
        public string? PrimaryAddress { get; set; }
        [DBColumn("pincode")]
        public string? PinCode { get; set; }
        [DBColumn("address2area")]
        public ObjectReference? BranchArea { get; set; }
        [DBColumn("address2city")]
        public ObjectReference? BranchCity { get; set; }
        [DBColumn("address2district")]
        public ObjectReference? BranchDistrict { get; set; }
        [DBColumn("address2state")]
        public ObjectReference? BranchState { get; set; }
        [DBColumn("address2country")]
        public ObjectReference? BranchCountry { get; set; }
        [DBColumn("address2region")]
        public ObjectReference? Region { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdateDate { get; set; }

    }


    [ObjectInfo(@"db-object: tbl_branch_dept; row-id-seqname: seq_branch_dept; update-ignore: RowId,ParentRowId")]
    public class BusinessDepartments : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch2branch")]
        public int ParentRowId { get; set; }
        [DBColumn("dept2bus_dept")]
        public ObjectReference? DeptToDept { get; set; }
    }


    [ObjectInfo(@"db-object: tbl_Branch_Area_Mapping; row-id-seqname: seq_Branch_Area_Mapping; update-ignore: RowId,ParentRowId")]
    public class MultiArea : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch2branch")]
        public int ParentRowId { get; set; }
        [DBColumn("area2area")]
        public ObjectReference? AreaToArea{ get; set; }
    }


    [ObjectInfo(@"db-object: tbl_Branch_Booking_Agent; row-id-seqname: seq_Branch_Booking_Agent; update-ignore: RowId,ParentRowId")]
    public class BookingAgent : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch2branch")]
        public int ParentRowId { get; set; }
        [DBColumn("agent2bus_cust")]
        public ObjectReference? PartyToBus { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_Branch_Delivery_Agent; row-id-seqname: seq_Branch_Delivery_Agent; update-ignore: RowId,ParentRowId")]
    public class DeliveryAgent : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch2branch")]
        public int ParentRowId { get; set; }
        [DBColumn("agent2bus_cust")]
        public ObjectReference? PartyToBus { get; set; }
    }


    [ObjectInfo(@"db-object: tbl_branch_target; row-id-seqname: seq_branch_target; update-ignore: RowId,ParentRowId")]
    public class BranchTarget : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branch2branch")]
        public int ParentRowId { get; set; }
        [DBColumn("month")]
        public int? Month { get; set; }
        [DBColumn("year")]
        public int? Year { get; set; }
        [DBColumn("amount")]
        public double? Amount { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
    }
}






