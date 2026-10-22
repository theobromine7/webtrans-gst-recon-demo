using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicalType
{
    public class VehicalTypeEntity
    {
        public VehicalType VehicalType { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_VEHICLE_TYPE; row-id-seqname: seq_VEHICAL_TYPE;")]
    public class VehicalType : BaseDataObject 
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("type_id")]
        public string? type_id { get; set; }

        [DBColumn("carry_capacity")]
        public int? CarryCapacity { get; set; }

        [DBColumn("height")]
        public double? height { get; set; }

        [DBColumn("length")]
        public double? length { get; set; }

        [DBColumn("widht")]
        public double? widht { get; set; }

        [DBColumn("Make")]
        public string? Make { get; set; }


        [DBColumn("Model")]
        public string? Model { get; set; }

        [DBColumn("year")]
        public string? Year { get; set; }


        [DBColumn("no_tyre_in_front")]
        public int? no_tyre_in_front { get; set; }

        [DBColumn("no_tyre_in_rear")]
        public int? no_tyre_in_rear { get; set; }

        [DBColumn("no_tyre_in_centre")]
        public int? no_tyre_in_centre { get; set; }

        [DBColumn("vehicle_status2app_elm")]
        public ObjectReference? Vehical_Status  { get; set; }
        


    }
}
