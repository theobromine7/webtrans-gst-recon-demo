using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.MathadiContract;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.MathadiEntry
{

    public class MathadiEntryEntity : BaseDataObject
    {
        public MathadiEntryHead mathadiEntryHead { get; set; }
        public List<MathadiEntryDetails> mathadiEntryDetails { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_MATHADIHEAD; row-id-seqname: seq_MATHADIHEAD;")]
    public class MathadiEntryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("mathadi_id")]
        public string MathadiId { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("extraweight")]
        public Double? ExtraWeight { get; set; }
        [DBColumn("extradelamount")]
        public Double? ExtraDelAmount { get; set; }
        [DBColumn("mathadihead2bus_cust")]
        public ObjectReference Vendor { get; set; }      
        [DBColumn("fromdate")]
        public DateTime? FromDate { get; set; }
        [DBColumn("todate")]
        public DateTime? ToDate { get; set; }
        [DBColumn("IsFinal")]
        public bool IsFinal { get; set; }
        public bool IsRead { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_MATHADIDETAILS; row-id-seqname: seq_MATHADIDETAILS;")]
    public class MathadiEntryDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("mathadidetail2mathadihead")]
        public int ParentRowId { get; set; }
        [DBColumn("lr_id")]
        public string LrId { get; set; }      
        [DBColumn("mathadidetail2lr_head")]
        public int LrRowId { get; set; }
        [DBColumn("type")]
        public string DocType { get; set; }   
        [DBColumn("doc_no")]
        public string DocNo { get; set; }     
        [DBColumn("doc_row_id")]
        public int DocNoRowId { get; set; }   
        [DBColumn("doc_date")]
        public DateTime DocDate { get; set; }   
        [DBColumn("vehicle_no")]
        public string VehicleNo { get; set; }  
        [DBColumn("vehicle_no_row_id")]
        public int? VehicleNoRowId { get; set; } 
        [DBColumn("mweight")]
        public Double Weight { get; set; }  
        [DBColumn("amount")]
        public Double Amount { get; set; }
        [DBColumn("rate")]
        public Double Rate { get; set; }
    }
}
