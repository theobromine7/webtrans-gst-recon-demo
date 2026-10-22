using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDS
{



    public class TdsMasterEntity : BaseDataObject
    {
        public TDSDataModel? tdsDataModel { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_TDS_MASTER; row-id-seqname: seq_TDS_MASTER;update-ignore: CreateDate,CreateUser,CreatedByBranch;")]

    public class TDSDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("effectivedate")]
        public DateTime? EffectiveDate { get; set; }

        [DBColumn("tds")]
        public double? Tds { get; set; }

        [DBColumn("schrg")]
        public double? Schrg { get; set; }

        [DBColumn("edu_cess")]
        public double? EduCess { get; set; }

        [DBColumn("hedu_cess")]
        public double? HEduCess { get; set; }

        [DBColumn("totalpercentage")]
        public double? TotalPercentage { get; set; }

        [DBColumn("tds_master2tds_nature")]
        public ObjectReference? TdsNature { get; set; }

        [DBColumn("tdsmaster2app_elm")]
        public ObjectReference? Status { get; set; }

        [DBColumn("title")]
        public string Title { get; set; }     

        [DBColumn("taxrate")]
        public double? TaxRate { get; set; }

        [DBColumn("single_threshold")]
        public double? SingleThreshold { get; set; }

        [DBColumn("cumulative_threshold")]
        public double? CumulativeThreshold { get; set; }

        //[DBColumn("tds2ledger")]
        //public ObjectReference? Ledger { get; set; }

        [DBColumn("category_id")]
        public ObjectReference? CategoryId { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("create_user")]
        public int? CreateUser { get; set; }

        [DBColumn("modify_user")]
        public int? ModifyUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdby_branch")]
        public int? CreatedByBranch { get; set; }

        [DBColumn("updatedby_branch")]
        public int? UpdatedByBranch { get; set; }
    }
}
