using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.HsnMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.MainGroupMaster
{    
    public class MainGroupEntity
    {
        public MainGroupModel mainGroup { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_maingroup; row-id-seqname: seq_maingroup;")]
    public class MainGroupModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("groupname")]
        public string? GroupName { get; set; }
        [DBColumn("pnature")]
        public string? Nature { get; set; }
        [DBColumn("posted")]
        public int? Posted { get; set; }
        [DBColumn("maingroup2maingrp")]
        public ObjectReference? MainGroupToMainGroup { get; set; }
        [DBColumn("maingroup2bus_acc")]
        public ObjectReference? CompanyName { get; set; }
        [DBColumn("isedit")]
        public bool IsEdit { get; set; }
        [DBColumn("grp_ref")]
        public string? GroupReference { get; set; }
    }
}
