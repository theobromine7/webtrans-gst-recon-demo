using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDS;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDSNature
{
    public class TdsNatureEntity 
    {
        public TDSNatureDataModel tdsNatureDataModel { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_TDS_NATURE; row-id-seqname: seq_TDS_NATURE;update-ignore: CreateDate,CreateUser,CreatedByBranch;")]
    public class TDSNatureDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("tds_nature")]
        public string? TDSNature { get; set; }
        [DBColumn("tds_nature2app_elm")]
        public ObjectReference? Status { get; set; }
        [DBColumn("tds_nature2ledger")]
        public ObjectReference? Ledger { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("create_user")]
        public ObjectReference? CreateUser { get; set; }

        [DBColumn("modify_user")]
        public ObjectReference? ModifyUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("CreatedBy_Branch")]
        public ObjectReference? CreatedByBranch { get; set; }

        [DBColumn("UpdatedBy_Branch")]
        public ObjectReference? UpdatedByBranch { get; set; }

    }
}
