using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Vehicle
{
    public class TactVehicleMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("rto_no")]
        public string? RtoNo { get; set; }
        [DBColumn("vehicle2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }
        [DBColumn("vehicle_ownership2app_elm")]
        public ObjectReference? VehicleNature { get; set; }
        [DBColumn("veh_vendor2account")]
        public ObjectReference? VehicleVendor { get; set; }
        //
        [DBColumn("rc_no")]
        public string? RcNo { get; set; }
        [DBColumn("pan_no")]
        public string? PanNo { get; set; }
        //
    }
}
