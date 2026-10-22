using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Microsoft.Identity.Client;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PerContract
{


    public class PreCntrEntity
    {
        public PreContractHead? preCntrHead { get; set; }
        public List<PreContractDetails>? preContractDetails { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_pre_contract_head; row-id-seqname: seq_tbl_pre_contract_head;")]
    public class PreContractHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("pre_contract_no")]
        public string PreContractNo { get; set; }

        [DBColumn("customer_gst_no")]
        public string CustomerGST_No { get; set; }

        [DBColumn("customer_id")]
        public ObjectReference CustomerId { get; set; }

        [DBColumn("customer_name")]
        public string CustomerName { get; set; }

        [DBColumn("customer_address")]
        public string CustomerAddress { get; set; }
        [DBColumn("mobile_number")]
        public string MobileNumber { get; set; }

        [DBColumn("cntr_start_date")]
        public String CntrStartDate { get; set; }

        [DBColumn("cntr_end_date")]
        public String CntrEndDate { get; set; }

        [DBColumn("cntr_effective_date")]
        public String CntrEffectiveDate { get; set; }

        [DBColumn("cntr_status2app_elm")]
        public ObjectReference CntrStatus2AppElm { get; set; }

        [DBColumn("cntr_Remark")]
        public string CntrRemark { get; set; }

        [DBColumn("cntr_created2bus_acc")]
        public ObjectReference CntrCreated2BusAcc { get; set; }

        [DBColumn("cntr_created2branch")]
        public ObjectReference CntrCreated2Branch { get; set; }

        [DBColumn("cntr_created2bus_dept")]
        public ObjectReference CntrCreated2BusDept { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("createdby")]
        public int CreatedBy { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("modifyby")]
        public int ModifyBy { get; set; }

        [DBColumn("Approved_Date")]
        public DateTime? ApprovedDate { get; set; }

        [DBColumn("approvedby")]
        public int ApprovedBy { get; set; }

        [DBColumn("approved_remark")]
        public string ApprovedRemark { get; set; }

        [DBColumn("IsDisableModify")]
        public int IsDisableModify { get; set; } = 0;

        [DBColumn("IsApproved")]
        public int IsApproved { get; set; } = 0;

    }

    [ObjectInfo(@"db-object: tbl_pre_contract_details; row-id-seqname: seq_tbl_pre_contract_details;")]
    public class PreContractDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("cntr_det2cntr_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("cntfrmbr2branch")]
        public ObjectReference CntFrmBr2Branch { get; set; } = new ObjectReference();

        [DBColumn("frmbr2branch")]
        public ObjectReference FrmBr2Branch { get; set; } = new ObjectReference();

        [DBColumn("cnttobr2branch")]
        public ObjectReference CntToBr2Branch { get; set; } = new ObjectReference();

        [DBColumn("tobr2branch")]
        public ObjectReference ToBr2Branch { get; set; } = new ObjectReference();

        [DBColumn("genunits2app_elm")]
        public ObjectReference GenUnits2AppElm { get; set; } = new ObjectReference();

        [DBColumn("units2app_elm")]
        public ObjectReference Units2AppElm { get; set; } = new ObjectReference();

        [DBColumn("items2app_elm")]
        public ObjectReference Items2AppElm { get; set; } = new ObjectReference();

        [DBColumn("pkg_type2app_elm")]
        public ObjectReference PkgType2AppAlm { get; set; } = new ObjectReference();
        [DBColumn("FromKM")]
        public Double FromKM { get; set; } = 0.0;

        [DBColumn("ToKM")]
        public Double ToKM { get; set; } = 0.0;

        [DBColumn("freight_rate")]
        public Double FreightRate { get; set; } = 0.0;

        [DBColumn("express_charges")]
        public Double ExpressCharges { get; set; } = 0.0;

        [DBColumn("hamali_rate")]
        public Double HamaliRate { get; set; } = 0.0;

        [DBColumn("door_delivery_rate")]
        public Double doordeliveryrate { get; set; } = 0.0;

        [DBColumn("cone2bus_cust")]
        public ObjectReference Cone2BusCust { get; set; } = new ObjectReference();

        [DBColumn("vehi_type2app_elm")]
        public ObjectReference VehiType2AppElm { get; set; } = new ObjectReference();

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("createdby")]
        public int CreatedBy { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("modifyby")]
        public int ModifyBy { get; set; }



    }


    public class PreCntrList
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("pre_contract_no")]
        public string PreContractNo { get; set; }

        [DBColumn("customer_gst_no")]
        public string CustomerGST_No { get; set; }

        [DBColumn("customer_id")]
        public string Customer_Id { get; set; }

        [DBColumn("customer_name")]
        public string CustomerName { get; set; }

        [DBColumn("customer_address")]
        public string CustomerAddress { get; set; }
        [DBColumn("mobile_number")]
        public string MobileNumber { get; set; }

        [DBColumn("cntr_start_date")]
        public String CntrStartDate { get; set; }

        [DBColumn("cntr_end_date")]
        public String CntrEndDate { get; set; }

        [DBColumn("cntr_effective_date")]
        public String CntrEffectiveDate { get; set; }

        [DBColumn("cntr_status2app_elm")]
        public ObjectReference CntrStatus2AppElm { get; set; }

        [DBColumn("cntr_Remark")]
        public string CntrRemark { get; set; }

        [DBColumn("cntr_created2bus_acc")]
        public ObjectReference CntrCreated2BusAcc { get; set; }

        [DBColumn("cntr_created2branch")]
        public ObjectReference CntrCreated2Branch { get; set; }

        [DBColumn("cntr_created2bus_dept")]
        public ObjectReference CntrCreated2BusDept { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("createdby")]
        public int CreatedBy { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("modifyby")]
        public int ModifyBy { get; set; }

        [DBColumn("Approved_Date")]
        public DateTime? ApprovedDate { get; set; }

        [DBColumn("approvedby")]
        public int ApprovedBy { get; set; }

        [DBColumn("approved_remark")]
        public string ApprovedRemark { get; set; }

        [DBColumn("IsDisableModify")]
        public int IsDisableModify { get; set; } = 0;

    }

    public class PartyHistoryList
    {
        [DBColumn("PartyName")]
        public string PartyName { get; set; }

        [DBColumn("PartyCreateDate")]
        public string PartyCreateDate { get; set; }
        [DBColumn("LastDocCreationDt")]
        public string LastDocCreationDt { get; set; }

        [DBColumn("PartyAgeInDay")]

        public int PartyAgeInDay { get; set; } = 0;
        [DBColumn("BranchName")]

        public string BranchName { get; set; }
        [DBColumn("DocCount")]

        public int DocCount { get; set; } = 0;
        [DBColumn("TotalQty")]

        public int TotalQty { get; set; } = 0;
        [DBColumn("TotalWeight")]

        public int TotalWeight { get; set; } = 0;
        

    }

}
