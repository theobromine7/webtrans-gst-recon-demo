using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseContract;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.FranchiseContract
{
    public class FranchisecontractEntity
    {
        public FranchiseContractHead? franchisecontracthead { get; set; }
        public List<FranchiseContractDetail>? franchisecontractDetail { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_contract_head_franchise; row-id-seqname: seq_franchise_contract_head; update-ignore:CreatedBy,CreatedByBranch,CreateDate; insert-ignore:UpdateDate,UpdatedBy")]

    public class FranchiseContractHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("contract_id")]
        public string ContractId { get; set; }
        [DBColumn("customer2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("description")]
        public string Description { get; set; }
        [DBColumn("start_date")]
        public DateTime? StartDate { get; set; }
        [DBColumn("end_date")]
        public DateTime? EndDate { get; set; }
        [DBColumn("status2app_elm")]
        public ObjectReference? Status { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("create_user")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("modify_user")]
        public ObjectReference? UpdatedBy { get; set; }
        [DBColumn("branch2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("isselfcontract")]
        public bool? IsSelfContract { get; set; }
        [DBColumn("ratetype2app_elm")]
        public ObjectReference? FranchiseType { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_contract_details_franchise; row-id-seqname: seq_franchise_contract_detail;")]

    public class FranchiseContractDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("contract_id2contract_head")]
        public int ParentRowId { get; set; }
        [DBColumn("geo_scope2app_elm")]
        public ObjectReference? GeoScope { get; set; }
        [DBColumn("from_location")]
        public ObjectReference? FromLocation { get; set; }
        [DBColumn("to_location")]
        public ObjectReference? ToLocation { get; set; }
        [DBColumn("transport_mode2app_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("charge2charge_head")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("km_start")]
        public int FromKm { get; set; }
        [DBColumn("km_end")]
        public int ToKm { get; set; }
        [DBColumn("weight_start")]
        public int UnitStart { get; set; }
        [DBColumn("weight_end")]
        public int UnitEnd { get; set; }
        [DBColumn("minimum_weight")]
        public double MinimumWeight { get; set; }
        [DBColumn("charge_unit2app_elm")]
        public ObjectReference? ChargeUnit { get; set; }
        [DBColumn("charge_apply_type2app_elm")]
        public ObjectReference? ChargeType { get; set; }
        [DBColumn("rate_amount")]
        public double RateAmount { get; set; }
        [DBColumn("consignor2bus_cust")]
        public ObjectReference? Consignor { get; set; }
        [DBColumn("consignee2bus_cust")]
        public ObjectReference? Consignee { get; set; }
        
    }
}
