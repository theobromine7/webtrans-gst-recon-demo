using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyDivisor
{
    public class PartyDivisorEntity
    {
        public PartyDivisorDataModel partydivisor { get; set; }
    }

    [ObjectInfo(@"db-object: Tbl_Party_Divisor; row-id-seqname: seq_Party_Divisor;")]
    public class PartyDivisorDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("cust_row_id")]
        public ObjectReference? CustomerId { get; set; }

        [DBColumn("transportmode2applist")]
        public ObjectReference? TransportMode { get; set; }

        [DBColumn("Divisor")]
        public double? Divisor { get; set; }
    }
}
