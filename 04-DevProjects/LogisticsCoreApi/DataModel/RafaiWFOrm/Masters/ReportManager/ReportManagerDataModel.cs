using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Employee;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ReportManager
{
    public class ReportManagerEntity : BaseDataObject
    {
        public ReportConfig? reportConfig { get; set; }
        public List<LogicalSqlConfig> logicalSqlConfigs { get; set; }
        public List<ReportColumnConfig> reportColumnConfigs { get; set; }
    }

    [ObjectInfo(@"db-object: s_report_config; row-id-seqname: seq_report_config;")]

    public class ReportConfig : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("report_id")]
        public string ReportId { get; set; }
        [DBColumn("report_type")]
        public ObjectReference? Type { get; set; }
        [DBColumn("active")]
        public bool IsActive { get; set; }
        [DBColumn("title")]
        public string Title { get; set; }
        [DBColumn("logical_sql_id")]
        public string LogicalSqlId { get; set; }
        [DBColumn("pageload_method_name")]
        public string PageloadMethodName { get; set; }
        [DBColumn("comments")]
        public string? Comments { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }        									

    }

    [ObjectInfo(@"db-object: s_logical_sql_config; row-id-seqname: seq_logical_sql_config;")]

    public class LogicalSqlConfig : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("sql_logical_id")]
        public string SqlLogicalId { get; set; }
        [DBColumn("version")]
        public int? Version { get; set; }
        [DBColumn("active")]
        public bool IsActive { get; set; }
        [DBColumn("version_comments")]
        public string? VersionComments { get; set; }
        [DBColumn("sql_actual_name")]
        public string? SqlActualName { get; set; }
        [DBColumn("sql_type")]
        public int? SqlType { get; set; }
        [DBColumn("sql_query")]
        public string? SqlQuery { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }

    }

    [ObjectInfo(@"db-object: s_report_column_config; row-id-seqname: seq_report_column_config;")]
    public class ReportColumnConfig : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("column_config2report")]
        public int ParentRowId { get; set; }
        [DBColumn("version")]
        public int? Version { get; set; }
        [DBColumn("active")]
        public bool IsActive { get; set; }
        [DBColumn("column_definations")]
        public string? ColumnDefinations { get; set; }
        [DBColumn("report_unique_column")]
        public string? ReportUniqueColumn { get; set; }
        [DBColumn("comments")]
        public string? Comments { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }

    }
}
