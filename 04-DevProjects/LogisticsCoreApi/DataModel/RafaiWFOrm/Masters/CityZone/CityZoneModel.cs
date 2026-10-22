using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CityZone
{
    internal class CityZoneEntity
    {
        public CityZoneHead? CityZoneHead { get; set; }

        public List<CityZoneDetail>? CityZoneDetail { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_city_zone_head; row-id-seqname: seq_tbl_city_zone_head; update-ignore:CreatedByUser,CreatedDate; insert-ignore:UpdatedDate,UpdatedByUser;")]
    public class CityZoneHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("Title")]
        public string Tittle { get; set; }

        [DBColumn("customer2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("create_user")]
        public ObjectReference? CreatedByUser { get; set; }
        [DBColumn("modify_user")]
        public ObjectReference? UpdatedByUser { get; set; }

    }
    [ObjectInfo(@"db-object: tbl_city_zone_details; row-id-seqname: seq_tbl_city_zone_details;")]
    public class CityZoneDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("city2city")]
        public ObjectReference? City { get; set; }

        [DBColumn("city_zone2city_zone_head")]
        public int ParentRowId { get; set; }
    }

}
