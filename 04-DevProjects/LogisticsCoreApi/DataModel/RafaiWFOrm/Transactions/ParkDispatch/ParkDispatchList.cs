using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ParkDispatch
{
    public class ParkDispatchList
    {
        public int RowId { get; set; }
        public string? lHSNo { get; set; }
        public string? RTONo { get; set; }
        public string? VehicleType { get; set; }
        public int? Capacity { get; set; }
        public ObjectReference? FromBranch { get; set; }
        public ObjectReference? CurrentBranch { get; set; }
        public ObjectReference? ToBranch { get; set; }

        public ObjectReference? LHSStatus { get; set; }
        public string? GDMIds { get; set; }
        public string? UnloadSpace { get; set; }
        public string? CurrentLoad { get; set; }
        public string? driver_name { get; set; }
        public string? driver_contact { get; set; }
        public string? create_dt { get; set; }
        

    }
}
