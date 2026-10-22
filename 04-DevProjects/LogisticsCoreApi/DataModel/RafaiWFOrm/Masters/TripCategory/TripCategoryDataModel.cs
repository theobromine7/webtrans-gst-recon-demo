using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TripCategory
{
   
        public class TripCategoryEntity : BaseDataObject
        {
            public TripCategoryDataModel? tripCategoryDataModel { get; set; }


        }

        [ObjectInfo(@"db-object: TBL_TRIP_CATEGORY; row-id-seqname: seq_TRIP_CATEGORY;update-ignore: CreateDate,CreateUser,CreatedByBranch;")]

        public class TripCategoryDataModel : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; }                         

            [DBColumn("category")]
            public string? Category { get; set; }

            [DBColumn("prefix")]
             public string? Prefix { get; set; }
        
            [DBColumn("create_date")]
            public DateTime? CreateDate { get; set; }

            [DBColumn("modify_date")]
            public DateTime? ModifyDate { get; set; }

            [DBColumn("create_user")]
            public int? CreateUser { get; set; }

            [DBColumn("modify_user")]
            public int? ModifyUser { get; set; }

            [DBColumn("createdIP")]
            public string? CreatedIP { get; set; }

            [DBColumn("updatedIP")]
            public string? UpdatedIP { get; set; }

            [DBColumn("created_branch")]
            public int? CreatedByBranch { get; set; }

            [DBColumn("updated_branch")]
            public int? UpdatedByBranch { get; set; }
        }
   
}
