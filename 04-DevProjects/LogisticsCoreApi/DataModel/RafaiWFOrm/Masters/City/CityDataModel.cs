using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.City
{
    public class CityDataEntity : BaseDataObject
    {
        public CityDataMaster CityDataMaster { get; set; }
    }
  
        [ObjectInfo("db-object: TBL_CITY; row-id-seqname: seq_TBL_CITY;")]
        public class CityDataMaster : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; } = -1;
            [DBColumn("city_name")]
            public string? City { get; set; }
            [DBColumn("city2state")]
            public ObjectReference? State { get; set; }
    

        }
    }

