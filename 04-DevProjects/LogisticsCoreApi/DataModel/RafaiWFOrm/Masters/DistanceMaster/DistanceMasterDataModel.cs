using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DistanceMaster
{
    public class DistanceMasterDataModel
    {
        public class DistanceMasterEntity : BaseDataObject
        {
           // public DistanceHead? gdmHead { get; set; }
            public BranchToBranch dBranchToBranch { get; set; }

            public BranchToArea dBranchToArea { get; set; }

            public PincodeToPincode dPincodeToPincode { get; set; }


        }

        [ObjectInfo(@"db-object: tbl_BranchToBranch; row-id-seqname: seq_BranchToBranch;")]
        public class BranchToBranch : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; }

            [DBColumn("From_branch2branch ")]
            public ObjectReference FromBranch { get; set; }

            [DBColumn("To_branch2branch")]
            public ObjectReference ToBranch { get; set; }
            
            [DBColumn("distance")]
            public Double Distance { get; set; }

            //public int DbAction { get; set; }

        }


        [ObjectInfo(@"db-object: tbl_BranchToArea; row-id-seqname: seq_BranchToArea;")]
        public class BranchToArea : BaseDataObject
        {

            [DBColumn("row_id")]
            public int RowId { get; set; }

            [DBColumn("From_branch2branch")]
            public ObjectReference FromBranch { get; set; }

            [DBColumn("To_area2area")]
            public ObjectReference ToArea { get; set; }

            [DBColumn("distance")]
            public Double Distance { get; set; }

            [DBColumn("is_Oda")]
            public Boolean IsOda { get; set; }

          //  public int DbAction { get; set; }

        }


        [ObjectInfo(@"db-object: tbl_PincodeToPincode; row-id-seqname: seq_PincodeToPincode;")]
        public class PincodeToPincode : BaseDataObject
        {

            [DBColumn("row_id")]
            public int RowId { get; set; }

            [DBColumn("From_pincode2area")]
            public ObjectReference FromPincode { get; set; }

            [DBColumn("To_pincode2area")]
            public ObjectReference ToPincode { get; set; }

            [DBColumn("distance")]
            public Double Distance { get; set; }

            [DBColumn("is_Oda")]
            public Boolean IsOda { get; set; }

         

        }
    }
}

