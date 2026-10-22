using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Ledgers
{

    public class LedgersEntity
    {
        public LedgersDataModel ledgersDataModel { get; set; }
        public Ledgers2CostCategory ledgers2CostCategory { get; set; }
        public List<LedgersDepartment> ledgersDepartment { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_LEDGERS; row-id-seqname: seq_TBL_LEDGERS;update-ignore: CreateUser,CreateDate,CreatedByBranch;")]
    public class LedgersDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("sub_name")]
        public string? Ledger { get; set; }

        [DBColumn("sub_openbal")]
        public double? OpenBalance { get; set; }

        [DBColumn("billwisebalance")]
        public bool? BillwiseBalance { get; set; } = false;


        [DBColumn("ledgers2maingroup")]
        public ObjectReference? Ledgers2Maingroup { get; set; }

        [DBColumn("groupname")]
        public string? Groupname { get; set; }


        [DBColumn("short_name")]
        public string? ShortName { get; set; }

        //[DBColumn("pnature")]
        //public string? Pnature { get; set; }

        [DBColumn("obj_status2app_elm")]
        public ObjectReference? Status { get; set; }

        //[DBColumn("ledger2address")]
        //public ObjectReference? ledger2address { get; set; }

        [DBColumn("ledger2bus_acc")]
        public ObjectReference? Ledger2BusAcc { get; set; }

        [DBColumn("cost_center_appl")]
        public bool? CostCenterApplicable { get; set; } = false;

        [DBColumn("ledgers_obj_type2app_elm")]
        public ObjectReference? LedgersObjType2AppElm { get; set; }
        [DBColumn("effective_dt")]
        public DateTime? EffectiveDate { get; set; }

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

    [ObjectInfo(@"db-object: TBL_M2M_M2M_LEDGERS2COST_CATEGORY;")]
    public class Ledgers2CostCategory : BaseDataObject
    {

        [DBColumn("row_id_137")]      
        public int ParentRowId { get; set; }

        [DBColumn("row_id_179")]
        public ObjectReference? CostCategory { get; set; }


    }
    [ObjectInfo(@"db-object: TBL_LEDGERS_DEPT; row-id-seqname: seq_LEDGERS_DEPT")]
    public class LedgersDepartment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int? RowId { get; set; } = -1;        

        [DBColumn("ledger2ledgers")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("dept2bus_dept")]
        public ObjectReference? Department { get; set; }


    }
}