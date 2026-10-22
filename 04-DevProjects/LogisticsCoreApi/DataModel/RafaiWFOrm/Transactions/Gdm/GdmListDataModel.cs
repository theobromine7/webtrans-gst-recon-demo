using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm
{
    internal class GdmList
    {

        public int RowId { get; set; }
        public string? GdmId { get; set; }
        public string? GdmType { get; set; }
        public string? GdmStatus { get; set; }
        public string CreateDate { get; set; }
        public string GdmVehicleNo { get; set; }
        public string ToBranch { get; set; }
        

    }
}
