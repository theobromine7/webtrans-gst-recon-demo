using System;
using System.Collections.Generic;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation
{
    /// <summary>
    /// One document imported from GSTR-1 or GSTR-2B.
    /// </summary>
    public class ReconGstDoc
    {
        public string ReturnType { get; set; } = "GSTR1";
        public string Section { get; set; } = "";
        public string DocType { get; set; } = "INV";
        public string OurGstin { get; set; } = "";
        public string ReturnPeriod { get; set; } = "";
        public string CounterpartyGstin { get; set; } = "";
        public string CounterpartyName { get; set; } = "";
        public string DocNo { get; set; } = "";
        public string DocNoRaw { get; set; } = "";
        public DateTime? DocDate { get; set; }
        public string? OriginalDocNo { get; set; }
        public DateTime? OriginalDocDate { get; set; }
        public string? PlaceOfSupply { get; set; }
        public bool ReverseCharge { get; set; }
        public decimal TaxableValue { get; set; }
        public decimal Igst { get; set; }
        public decimal Cgst { get; set; }
        public decimal Sgst { get; set; }
        public decimal Cess { get; set; }
        public decimal InvoiceValue { get; set; }
        public decimal? GstRate { get; set; }
        public string? HsnSac { get; set; }
        public string? Irn { get; set; }
        public string? ItcEligibility { get; set; }
        public bool? ItcAvailable { get; set; }
        public string? RawJson { get; set; }
        public List<ReconGstDocLine> Lines { get; set; } = new List<ReconGstDocLine>();
    }

    public class ReconGstDocLine
    {
        public int LineNo { get; set; }
        public string? HsnSac { get; set; }
        public decimal? GstRate { get; set; }
        public decimal TaxableValue { get; set; }
        public decimal Igst { get; set; }
        public decimal Cgst { get; set; }
        public decimal Sgst { get; set; }
        public decimal Cess { get; set; }
        public string? RawJson { get; set; }
    }

    /// <summary>
    /// One table/row of the filed GSTR-3B summary.
    /// </summary>
    public class ReconGstr3BRow
    {
        public string TableNo { get; set; } = "";
        public string Description { get; set; } = "";
        public decimal TaxableValue { get; set; }
        public decimal Igst { get; set; }
        public decimal Cgst { get; set; }
        public decimal Sgst { get; set; }
        public decimal Cess { get; set; }
        public decimal? ItcAvailable { get; set; }
        public decimal? ItcReversed { get; set; }
        public decimal? ItcNet { get; set; }
        public decimal? PaidCash { get; set; }
        public decimal? PaidCredit { get; set; }
        public string? RawJson { get; set; }
    }

    public class ReconImportResult
    {
        public int TotalRows { get; set; }
        public int SuccessRows { get; set; }
        public int ErrorRows { get; set; }
        public List<string> Errors { get; set; } = new List<string>();
    }
}
