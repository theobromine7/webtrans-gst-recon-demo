using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.StationryMaster
{
    public class StationryMasterEntity
    {
        public StationryMasterModel stationry { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_STATIONRY; row-id-seqname: seq_STATIONRY;")]
    public class StationryMasterModel : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("statnry2branch")]
        public ObjectReference? Branch { get; set; }
        [DBColumn("statnry2bus_cust")]
        public ObjectReference? PartyName { get; set; }
        [DBColumn("numbering_scheme2app_elm")]
        public ObjectReference? NumberingScheme { get; set; }
        [DBColumn("statnry2doc_type")]
        public ObjectReference? DocType { get; set; }
        [DBColumn("statnry_alfa_code")]
        public string? StationryAlfaCode { get; set; }
        [DBColumn("start_number")]
        public int? StartNumber { get; set; }
        [DBColumn("end_number")]
        public int? EndNumber { get; set; }
        [DBColumn("current_number")]
        public int? CurrentNumber { get; set; }        
        [DBColumn("effective_date")]
        public DateTime? EffectiveDate { get; set; }     

    }
}



