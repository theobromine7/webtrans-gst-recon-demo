using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetAllocation;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ChargeTemplate
{
    public class ChargeTemplateEntity
    {
        public ChargeTemplateHead tmplHead { get; set; }
        public List<ChargeTemplateDetails> tmplDetails { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_CHRG_TMPL_DEF; row-id-seqname: seq_CHRG_TMPL_DEF;")]
    public class ChargeTemplateHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("tml_id")]
        public string? TmlId { get; set; }        
        [DBColumn("creation_dt")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("chrg_tmpl_def_round_type2app_list")]
        public ObjectReference? ChargeTemplateDefRoundType { get; set; } 				
    }

    [ObjectInfo(@"db-object: TBL_CHRG_TMPL_DET; row-id-seqname: seq_CHRG_TMPL_DET;")]

    public class ChargeTemplateDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("chrg_tmpl_det2chrg_tmpl_def")]
        public int ParentRowId { get; set; }
        [DBColumn("entry_type")]
        public string? EntryType { get; set; }
        [DBColumn("formula")]
        public string? Formula { get; set; }  
        [DBColumn("rank")]
        public int? Rank { get; set; }
        [DBColumn("chrg_tmpl_det2chrg_head")]
        public ObjectReference? ChargeTemlToChargeHead { get; set; }
        [DBColumn("need_to_settle")]
        public bool NeedToSettle { get; set; }
        public ObjectReference? ChargeCode { get; set; }

    }
}
