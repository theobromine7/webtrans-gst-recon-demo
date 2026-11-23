using System.Collections.Generic;
using System.Linq;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// The exact CN fields the AI Scan-to-Create flow reads off a document, and
    /// nothing else. This is deliberately a subset of the phone's CN_FIELDS registry
    /// (cn-field-config.ts): only fields a scanned invoice / e-way bill actually
    /// carries are here. Operator choices that never appear on a document - To Branch,
    /// Collection/Delivery Type, Transport Mode, GC Type, Packing Type, Units, Vehicle
    /// Type - are intentionally omitted; the operator still picks those (or their client
    /// defaults apply) on the confirmation screen. Billing Type and Payable By ARE read
    /// (PayType / PayableBy), because a GC prints them ("To Pay", "GC payable by Consignee").
    ///
    /// HSN is intentionally absent: the CN has no HSN field, so there is nowhere to
    /// store it (decided with the product owner).
    ///
    /// <see cref="EwbProvided"/> marks the fields the structured E-Way Bill lookup
    /// already returns authoritatively. In gap-fill mode (an EWB number was present)
    /// those are excluded from the Claude request, so the model is only asked for the
    /// hand-entered extras the EWB API does not carry (weights, vehicle, dates).
    /// </summary>
    public sealed class CnScanField
    {
        public string Key { get; }
        /// <summary>Plain-language name the model sees in the extraction list.</summary>
        public string Prompt { get; }
        /// <summary>"head" (one per CN) or "item" (one per goods line).</summary>
        public string Scope { get; }
        /// <summary>True when the structured E-Way Bill lookup already returns this.</summary>
        public bool EwbProvided { get; }

        public CnScanField(string sKey, string sPrompt, string sScope, bool lEwbProvided)
        {
            Key = sKey;
            Prompt = sPrompt;
            Scope = sScope;
            EwbProvided = lEwbProvided;
        }
    }

    public static class CnScanSchema
    {
        public const string Head = "head";
        public const string Item = "item";

        public static readonly IReadOnlyList<CnScanField> Fields = new List<CnScanField>
        {
            // Head ---------------------------------------------------------------
            new CnScanField("ConsignorName",    "consignor / shipper name",                 Head, true),
            new CnScanField("ConsignorGstNo",   "consignor GSTIN",                           Head, true),
            new CnScanField("ConsignorAddress", "consignor address",                         Head, true),
            // PIN codes let a party created from the scan get its area/city/state, and
            // pick the collection / delivery area, exactly like the e-way bill path.
            new CnScanField("ConsignorPincode", "consignor 6-digit PIN code (from the consignor address) - digits only", Head, true),
            new CnScanField("ConsigneeName",    "consignee / buyer name",                    Head, true),
            new CnScanField("ConsigneeGstNo",   "consignee GSTIN",                           Head, true),
            new CnScanField("ConsigneeAddress", "consignee address",                         Head, true),
            new CnScanField("ConsigneePincode", "consignee 6-digit PIN code (from the consignee address) - digits only", Head, true),
            new CnScanField("FromLocation",     "from / origin place or city",               Head, true),
            new CnScanField("ToLocation",       "to / destination place or city",            Head, true),
            new CnScanField("EwayBillNumber",   "12-digit e-way bill number (EWB No / E-Way Bill No) - digits only. Return null if no 12-digit number is labelled as an e-way bill. NEVER return a GSTIN, PAN, ENRL / enrolment no., transporter ID, GC / LR / docket no. or invoice no. here", Head, true),
            // Freight terms printed on a GC / LR. Not on an e-way bill, so asked in gap-fill too.
            new CnScanField("PayType",          "freight pay type / payment type printed on the document: exactly one of \"To Pay\", \"Paid\" or \"TBB\" (to be billed). Return null if not printed", Head, false),
            new CnScanField("PayableBy",        "who pays the freight (\"GC payable by\"): exactly one of \"Consignor\", \"Consignee\" or \"Billing Party\". Return null if not printed", Head, false),
            new CnScanField("VehicleNo",        "vehicle number",                            Head, false),
            new CnScanField("LrDate",           "document / invoice date (day first: DD/MM/YYYY)",                   Head, false),

            // Item (one object per goods line) -----------------------------------
            new CnScanField("PartNo",           "product / part name or code",               Item, true),
            new CnScanField("ItemDescription",  "goods description",                         Item, true),
            new CnScanField("ItemQty",          "number of packages / quantity",             Item, true),
            new CnScanField("InvoiceNo",        "invoice number",                            Item, true),
            new CnScanField("InvoiceAmount",    "invoice / goods value (number only)",       Item, true),
            new CnScanField("ItemActualWeight", "actual weight (number only)",               Item, false),
            new CnScanField("ItemChargedWeight","charged weight (number only)",              Item, false),
        };

        /// <summary>Fields of a scope, honouring gap-fill (drop EWB-provided ones).</summary>
        public static IEnumerable<CnScanField> ForScope(string sScope, bool lGapFill)
        {
            return Fields.Where(f => f.Scope == sScope && (!lGapFill || !f.EwbProvided));
        }
    }
}
