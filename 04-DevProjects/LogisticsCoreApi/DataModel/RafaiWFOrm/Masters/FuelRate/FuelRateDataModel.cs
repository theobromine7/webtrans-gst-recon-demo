using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.FuelRate
{
   
    public class FuelRateEntity
    {
        public FuelRateDataModel? fuelRateDataModel { get; set; }


    }
    [ObjectInfo(@"db-object:TBL_FUEL_RATE; row-id-seqname: seq_FUEL_RATE;update-ignore: CreateBranch2Branch,CreateDate,CreateUser;")]
    public class FuelRateDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }      

        [DBColumn("fuel_type2app_elm")]
        public ObjectReference? FuelType { get; set; }

        [DBColumn("month")]
        public int? Month { get; set; }

        [DBColumn("year")]
        public int? Year { get; set; }

        [DBColumn("rate")]
        public Double? Rate { get; set; }            

        [DBColumn("from_date")]
        public DateTime? FromDate { get; set; }

        [DBColumn("to_date")]
        public DateTime? ToDate { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("create_user")]
        public ObjectReference? CreateUser { get; set; }        

        [DBColumn("modify_user")]
        public ObjectReference? ModifyUser { get; set; }

        [DBColumn("create_branch2branch")]
        public ObjectReference? CreateBranch2Branch { get; set; }

        [DBColumn("update_branch2branch")]
        public ObjectReference? UpdateBranch2Branch { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }
    }

}
