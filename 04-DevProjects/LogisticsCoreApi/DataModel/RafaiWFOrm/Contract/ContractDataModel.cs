using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Contract
{
    public class BaseContractChargeRate
    {
        [DBColumn("row_id")]
        public int ChargeDetailsRowId { get; set; }
        [DBColumn("geo_scope_row_id")]
        public int GeoScopeRowId { get; set; }
        [DBColumn("mat_item2app_elm")]
        public int ItemTypeRowId { get; set; }
        [DBColumn("mat_pkg_type2app_elm")]
        public int PackingTypeRowId { get; set; }
        public ObjectReference? ItemType { get; set; }
        public ObjectReference? PackingType { get; set; }
        [DBColumn("chrg_code")]
        public string? ChargeCode { get; set; }
        [DBColumn("chrge_scope2app_elm")]
        public ObjectReference? ChargeHead { get; set; }
        public string? ChargeScopeTypeAsText { get; set; }
        public int ChargeScopeTypeAsInt { get; set; }
        [DBColumn("input1")]
        public int FromRange { get; set; }
        [DBColumn("input2")]
        public int ToRange { get; set; }
        [DBColumn("chrge_unit2app_elm")]
        public ObjectReference? GeneralUnits { get; set; }
        [DBColumn("applychrge_unit2app_elm")]
        public ObjectReference? ApplyChargeUnits { get; set; }
        [DBColumn("amount")]
        public Double? AmountRate { get; set; }
        [DBColumn("chrg_apply2app_elm")]
        public ObjectReference? ChargesUnits { get; set; }
        [DBColumn("extra_amount")]
        public Double? ExtraAmountRate { get; set; }
        [DBColumn("extra_chrg_units2app_elm")]
        public ObjectReference? ExtraChargesUnits { get; set; }
    }

    public class DrsSettlementContractChargeRate : BaseContractChargeRate 
    {
        [DBColumn("consignee_row_id")]
        public int ConsigneeRowId { get; set; }
    }    

    public class BaseAppliedChargeTmpl
    {
        [DBColumn("row_id")]
        public int ChargeRowId { get; set; }
        [DBColumn("chrg2chrg_head")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("chrg_index")]
        public int ChargeIndex { get; set; }
        [DBColumn("chrg_code")]
        public string? ChargeCode { get; set; }
        [DBColumn("applied_amount")]
        public double? AppliedAmount { get; set; }
        [DBColumn("chrg_dtls_row_id")]
        public int ChargeDetailsRowId { get; set; }
    }
}
