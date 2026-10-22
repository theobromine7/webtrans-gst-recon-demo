using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Dashboards
{
    internal class MyStockList
    { 
        public int RowId { get; set; } 
        public string? StockId { get; set; }
        public string? Consignee { get; set; }
        public string? Consignor { get; set; }
        public string? From { get; set; }
        public string? To { get; set; }
        public string? Weight { get; set; }
        public string? Quantity { get; set; }
       
    }

   
}
