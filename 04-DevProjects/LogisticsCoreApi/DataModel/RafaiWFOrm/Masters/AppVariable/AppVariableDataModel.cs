using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.AppVariable
{
    public class AppVariableEntity
    {
        public AppVariableDataModel appVar { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_APP_CONFIG_VAR; row-id-seqname: seq_APP_CONFIG_VAR;")]
    public class AppVariableDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("var_name")]
        public string? VariableName { get; set; }
        [DBColumn("def_value")]
        public string? DefaultValue { get; set; }
        [DBColumn("datatypes2app_elm")]
        public ObjectReference? DataTypes { get; set; }
        //[DBColumn("scope2app_elm")]
        //public ObjectReference? Scope { get; set; }
        //[DBColumn("var_type2app_elm")]
        //public ObjectReference? VarType { get; set; }
        [DBColumn("remark")]
        public string? Description { get; set; }
        [DBColumn("createdate")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("updatedate")]
        public DateTime? UpdatedDate  { get; set; }
        [DBColumn("used_in_pgname")]
        public string? PageName { get; set; }        										

    }
}
