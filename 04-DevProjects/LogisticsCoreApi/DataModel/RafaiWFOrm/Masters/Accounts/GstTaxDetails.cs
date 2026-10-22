using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts
{
    public class GstTaxDetails
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("cgst_reg")]
        public Double? CgstReg { get; set; }
        [DBColumn("sgst_reg")]
        public Double? SgstReg { get; set; }
        [DBColumn("igst_reg")]
        public Double? IgstReg { get; set; }
        [DBColumn("ugst_reg")]
        public Double? UgstReg { get; set; }
        [DBColumn("type_of_gst_tax")]
        public int TypeOfGstTax { get; set; }
        [DBColumn("effective_date")]
        public DateTime? EffectiveDate { get; set; }
        [DBColumn("active")]
        public Boolean Active { get; set; }
    }

}
