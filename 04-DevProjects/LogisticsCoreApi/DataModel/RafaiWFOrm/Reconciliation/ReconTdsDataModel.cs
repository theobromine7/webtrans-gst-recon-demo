using System;
using System.Collections.Generic;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation
{
    /// <summary>
    /// One line imported from a TDS statement (26AS / AIS / 16A / CSV template).
    /// </summary>
    public class ReconTdsEntry
    {
        public string SourceType { get; set; } = "TEMPLATE";
        public string TaxYear { get; set; } = "";
        public string Quarter { get; set; } = "";
        public string ReturnPeriod { get; set; } = "";
        public string DeductorTan { get; set; } = "";
        public string DeductorPan { get; set; } = "";
        public string DeductorName { get; set; } = "";
        public string SectionCode { get; set; } = "";
        public DateTime? TransactionDate { get; set; }
        public decimal GrossAmount { get; set; }
        public decimal TdsAmount { get; set; }
        public string CertificateNo { get; set; } = "";
        public string RawJson { get; set; } = "";
    }
}
