using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Reconciliation;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace LogisticsCoreApi.DataServices.Reconciliation.ReconParsers
{
    /// <summary>
    /// Parses a GST portal GSTR-1 JSON file into normalized documents and lines.
    /// Pure parser: no database writes.
    /// </summary>
    public static class Gstr1Parser
    {
        public const string ParserVersion = "GSTR1-1.0";

        public static List<ReconGstDoc> Parse(string sJson, string sOurGstin, string sReturnPeriod, out List<string> aErrors)
        {
            aErrors = new List<string>();
            var aDocuments = new List<ReconGstDoc>();

            JObject oRoot;
            try
            {
                oRoot = JObject.Parse(sJson);
            }
            catch (Exception oException)
            {
                aErrors.Add("The file is not valid JSON: " + oException.Message);
                return aDocuments;
            }

            /* The portal sometimes wraps the return in a "data" object.  Accept
               both the wrapped and the flat GSTR-1 shape. */
            JObject oData = oRoot["data"] as JObject ?? oRoot;

            string sGstin = GetString(oData, "gstin");
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = GetString(oRoot, "gstin");
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = sOurGstin;
            string sPeriod = GetReturnPeriod(GetString(oData, "fp"));
            if (string.IsNullOrWhiteSpace(sPeriod)) sPeriod = GetReturnPeriod(GetString(oRoot, "fp"));
            if (string.IsNullOrWhiteSpace(sPeriod)) sPeriod = sReturnPeriod;
            if (string.IsNullOrWhiteSpace(sPeriod))
            {
                aErrors.Add("Return period could not be determined. Supply 'ReturnPeriod' (yyyy-MM) or a valid 'fp' in the file.");
                return aDocuments;
            }

            ReadB2B(oData, "b2b", "B2B", sGstin, sPeriod, aDocuments, aErrors);
            ReadB2B(oData, "b2ba", "B2BA", sGstin, sPeriod, aDocuments, aErrors);
            ReadB2CL(oData, "b2cl", "B2CL", sGstin, sPeriod, aDocuments, aErrors);
            ReadB2CL(oData, "b2cla", "B2CLA", sGstin, sPeriod, aDocuments, aErrors);
            ReadCdnr(oData, "cdnr", "CDNR", sGstin, sPeriod, aDocuments, aErrors);
            ReadCdnr(oData, "cdnra", "CDNRA", sGstin, sPeriod, aDocuments, aErrors);
            ReadCdnr(oData, "cdnur", "CDNUR", sGstin, sPeriod, aDocuments, aErrors);
            ReadB2CS(oData, "b2cs", "B2CS", sGstin, sPeriod, aDocuments, aErrors);
            ReadExports(oData, "exp", "EXP", sGstin, sPeriod, aDocuments, aErrors);
            ReadNil(oData, "nil", "NIL", sGstin, sPeriod, aDocuments, aErrors);

            if (aDocuments.Count == 0)
            {
                aErrors.Add("No GSTR-1 B2B, B2C, credit-note, export or nil sections were found in the file.");
            }

            return aDocuments;
        }

        private static void ReadB2B(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aGroups) return;

            foreach (var oGroup in aGroups.OfType<JObject>())
            {
                string sCtin = GetString(oGroup, "ctin");
                string sName = GetString(oGroup, "cname");
                if (string.IsNullOrWhiteSpace(sName)) sName = GetString(oGroup, "trdnm");

                if (oGroup["inv"] is not JArray aInvoices) continue;
                foreach (var oInvoice in aInvoices.OfType<JObject>())
                {
                    try
                    {
                        var oDoc = BuildInvoice(oInvoice, sSection, sGstin, sPeriod, sCtin, sName);
                        oDoc.OriginalDocNo = NullIfEmpty(GetString(oInvoice, "oinum"));
                        oDoc.OriginalDocDate = ParseDate(GetString(oInvoice, "oidt"));
                        aDocuments.Add(oDoc);
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"B2B invoice '{GetString(oInvoice, "inum")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadB2CL(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aGroups) return;

            foreach (var oGroup in aGroups.OfType<JObject>())
            {
                if (oGroup["inv"] is not JArray aInvoices) continue;
                foreach (var oInvoice in aInvoices.OfType<JObject>())
                {
                    try
                    {
                        aDocuments.Add(BuildInvoice(oInvoice, sSection, sGstin, sPeriod, "", ""));
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"{sSection} invoice '{GetString(oInvoice, "inum")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadCdnr(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aGroups) return;

            foreach (var oGroup in aGroups.OfType<JObject>())
            {
                string sCtin = GetString(oGroup, "ctin");
                string sName = GetString(oGroup, "cname");
                if (string.IsNullOrWhiteSpace(sName)) sName = GetString(oGroup, "trdnm");

                if (oGroup["nt"] is not JArray aNotes) continue;
                foreach (var oNote in aNotes.OfType<JObject>())
                {
                    try
                    {
                        string sType = GetString(oNote, "typ").ToUpperInvariant();
                        string sDocType = sType == "D" ? "DBN" : "CRN";
                        var oDoc = BuildInvoice(oNote, sSection, sGstin, sPeriod, sCtin, sName,
                            GetString(oNote, "nt_num"), GetString(oNote, "nt_dt"), sDocType);
                        oDoc.OriginalDocNo = NullIfEmpty(GetString(oNote, "oinum"));
                        oDoc.OriginalDocDate = ParseDate(GetString(oNote, "oidt"));
                        aDocuments.Add(oDoc);
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"{sSection} note '{GetString(oNote, "nt_num")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadB2CS(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aRows) return;

            int nLine = 0;
            foreach (var oRow in aRows.OfType<JObject>())
            {
                try
                {
                    nLine++;
                    string sPos = GetString(oRow, "pos");
                    decimal nRate = GetDecimal(oRow, "rt");
                    var oDoc = new ReconGstDoc
                    {
                        Section = sSection,
                        DocType = "INV",
                        OurGstin = sGstin,
                        ReturnPeriod = sPeriod,
                        DocNoRaw = $"B2CS-{sPos}-{nRate.ToString("0.##", CultureInfo.InvariantCulture)}-{nLine}",
                        DocDate = PeriodFirstDay(sPeriod),
                        PlaceOfSupply = sPos,
                        CounterpartyGstin = "",
                        CounterpartyName = "B2C aggregate",
                        TaxableValue = GetDecimal(oRow, "txval"),
                        Igst = GetDecimal(oRow, "iamt"),
                        Cgst = GetDecimal(oRow, "camt"),
                        Sgst = GetDecimal(oRow, "samt"),
                        Cess = GetDecimal(oRow, "csamt"),
                        GstRate = nRate,
                        RawJson = oRow.ToString(Formatting.None)
                    };
                    oDoc.InvoiceValue = oDoc.TaxableValue + oDoc.Igst + oDoc.Cgst + oDoc.Sgst + oDoc.Cess;
                    FinaliseDoc(oDoc);
                    aDocuments.Add(oDoc);
                }
                catch (Exception oException)
                {
                    aErrors.Add($"B2CS row skipped: {oException.Message}");
                }
            }
        }

        private static void ReadExports(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aRows) return;

            foreach (var oRow in aRows.OfType<JObject>())
            {
                if (oRow["inv"] is not JArray aInvoices) continue;
                foreach (var oInvoice in aInvoices.OfType<JObject>())
                {
                    try
                    {
                        aDocuments.Add(BuildInvoice(oInvoice, sSection, sGstin, sPeriod, "", ""));
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"Export invoice '{GetString(oInvoice, "inum")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadNil(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JObject oNil) return;

            try
            {
                decimal nExempt = GetDecimal(oNil, "expt_amt");
                decimal nNil = GetDecimal(oNil, "nil_amt");
                decimal nNonGst = GetDecimal(oNil, "ngsup_amt");
                decimal nTotal = nExempt + nNil + nNonGst;
                if (nTotal == 0) return;

                var oDoc = new ReconGstDoc
                {
                    Section = sSection,
                    DocType = "INV",
                    OurGstin = sGstin,
                    ReturnPeriod = sPeriod,
                    DocNoRaw = "NIL-" + sPeriod,
                    DocDate = PeriodFirstDay(sPeriod),
                    CounterpartyName = "Nil / exempt aggregate",
                    TaxableValue = nTotal,
                    InvoiceValue = nTotal,
                    RawJson = oNil.ToString(Formatting.None)
                };
                FinaliseDoc(oDoc);
                aDocuments.Add(oDoc);
            }
            catch (Exception oException)
            {
                aErrors.Add("NIL section skipped: " + oException.Message);
            }
        }

        internal static ReconGstDoc BuildInvoice(JObject oInvoice, string sSection, string sGstin, string sPeriod,
            string sCtin, string sName, string? sDocNoOverride = null, string? sDocDateOverride = null, string sDocType = "INV")
        {
            string sDocNoRaw = sDocNoOverride ?? GetString(oInvoice, "inum");
            string sDocDate = sDocDateOverride ?? GetString(oInvoice, "idt");
            if (string.IsNullOrWhiteSpace(sDocDate)) sDocDate = GetString(oInvoice, "dt");
            DateTime? dDocDate = ParseDate(sDocDate);
            if (dDocDate == null) dDocDate = PeriodFirstDay(sPeriod);

            var oDoc = new ReconGstDoc
            {
                Section = sSection,
                DocType = sDocType,
                OurGstin = sGstin,
                ReturnPeriod = sPeriod,
                CounterpartyGstin = sCtin,
                CounterpartyName = sName,
                DocNoRaw = sDocNoRaw,
                DocDate = dDocDate,
                PlaceOfSupply = NullIfEmpty(GetString(oInvoice, "pos")),
                ReverseCharge = string.Equals(GetString(oInvoice, "rchrg"), "Y", StringComparison.OrdinalIgnoreCase),
                Irn = NullIfEmpty(GetString(oInvoice, "irn")),
                HsnSac = null,
                RawJson = oInvoice.ToString(Formatting.None)
            };

            int nLine = 0;
            JArray? aItems = oInvoice["itms"] as JArray ?? oInvoice["items"] as JArray;
            if (aItems != null)
            {
                foreach (var oItem in aItems.OfType<JObject>())
                {
                    nLine++;
                    var oDetail = oItem["itm_det"] as JObject ?? oItem;
                    if (oDetail == null) continue;

                    decimal nRate = GetDecimal(oDetail, "rt");
                    var oLine = new ReconGstDocLine
                    {
                        LineNo = nLine,
                        HsnSac = NullIfEmpty(GetString(oDetail, "hsn_sc")),
                        GstRate = nRate,
                        TaxableValue = GetDecimal(oDetail, "txval"),
                        Igst = GetDecimal(oDetail, "iamt"),
                        Cgst = GetDecimal(oDetail, "camt"),
                        Sgst = GetDecimal(oDetail, "samt"),
                        Cess = GetDecimal(oDetail, "csamt"),
                        RawJson = oDetail.ToString(Formatting.None)
                    };
                    oDoc.Lines.Add(oLine);
                    oDoc.TaxableValue += oLine.TaxableValue;
                    oDoc.Igst += oLine.Igst;
                    oDoc.Cgst += oLine.Cgst;
                    oDoc.Sgst += oLine.Sgst;
                    oDoc.Cess += oLine.Cess;
                }
            }

            if (oDoc.Lines.Count == 0)
            {
                oDoc.TaxableValue = GetDecimal(oInvoice, "txval");
                /* GSTR-1 uses iamt/camt/samt/csamt while GSTR-2B uses
                   igst/cgst/sgst/cess at document level.  Accept both. */
                oDoc.Igst = GetDecimal(oInvoice, "iamt");
                if (oDoc.Igst == 0) oDoc.Igst = GetDecimal(oInvoice, "igst");
                oDoc.Cgst = GetDecimal(oInvoice, "camt");
                if (oDoc.Cgst == 0) oDoc.Cgst = GetDecimal(oInvoice, "cgst");
                oDoc.Sgst = GetDecimal(oInvoice, "samt");
                if (oDoc.Sgst == 0) oDoc.Sgst = GetDecimal(oInvoice, "sgst");
                oDoc.Cess = GetDecimal(oInvoice, "csamt");
                if (oDoc.Cess == 0) oDoc.Cess = GetDecimal(oInvoice, "cess");
            }

            oDoc.InvoiceValue = GetDecimal(oInvoice, "val");
            if (oDoc.InvoiceValue == 0)
            {
                oDoc.InvoiceValue = oDoc.TaxableValue + oDoc.Igst + oDoc.Cgst + oDoc.Sgst + oDoc.Cess;
            }

            oDoc.GstRate = oDoc.Lines.Select(l => l.GstRate).FirstOrDefault(r => r.HasValue && r.Value > 0);
            oDoc.HsnSac = oDoc.Lines.Select(l => l.HsnSac).FirstOrDefault(h => !string.IsNullOrWhiteSpace(h));
            FinaliseDoc(oDoc);
            return oDoc;
        }

        private static void FinaliseDoc(ReconGstDoc oDoc)
        {
            oDoc.DocNo = NormalizeDocNo(oDoc.DocNoRaw);
            if (string.IsNullOrWhiteSpace(oDoc.DocNo))
            {
                oDoc.DocNo = NormalizeDocNo($"{(string.IsNullOrWhiteSpace(oDoc.CounterpartyGstin) ? "NOGSTIN" : oDoc.CounterpartyGstin)}-{oDoc.DocDate:yyyyMMdd}-{oDoc.InvoiceValue:0.00}");
                oDoc.DocNoRaw = oDoc.DocNo;
            }
        }

        public static string NormalizeDocNo(string? sDocNo)
        {
            if (string.IsNullOrWhiteSpace(sDocNo)) return "";
            string sValue = sDocNo.Trim().ToUpperInvariant();
            sValue = Regex.Replace(sValue, @"\s+", "");
            // Remove leading zeros only when the reference is purely numeric.
            if (Regex.IsMatch(sValue, @"^\d+$"))
            {
                sValue = sValue.TrimStart('0');
                if (sValue.Length == 0) sValue = "0";
            }
            return sValue;
        }

        public static DateTime? ParseDate(string? sDate)
        {
            if (string.IsNullOrWhiteSpace(sDate)) return null;
            string[] aFormats = { "dd-MM-yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "dd-MMM-yyyy", "dd MMM yyyy" };
            if (DateTime.TryParseExact(sDate.Trim(), aFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dValue))
                return dValue;
            if (DateTime.TryParse(sDate.Trim(), CultureInfo.InvariantCulture, DateTimeStyles.None, out dValue))
                return dValue;
            return null;
        }

        public static string GetReturnPeriod(string? sFp)
        {
            if (string.IsNullOrWhiteSpace(sFp)) return "";
            string sValue = sFp.Trim();
            if (Regex.IsMatch(sValue, @"^\d{6}$"))
            {
                string sMonth = sValue.Substring(0, 2);
                string sYear = sValue.Substring(2, 4);
                return $"{sYear}-{sMonth}";
            }
            if (Regex.IsMatch(sValue, @"^\d{4}-\d{2}$")) return sValue;
            return "";
        }

        private static DateTime PeriodFirstDay(string sPeriod)
        {
            if (DateTime.TryParseExact(sPeriod + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime dValue))
                return dValue;
            return new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1);
        }

        internal static string GetString(JObject oObject, string sName)
        {
            return oObject[sName]?.Type == JTokenType.Null ? "" : (oObject[sName]?.ToString() ?? "");
        }

        internal static decimal GetDecimal(JObject oObject, string sName)
        {
            var oToken = oObject[sName];
            if (oToken == null || oToken.Type == JTokenType.Null) return 0m;
            return decimal.TryParse(oToken.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out decimal nValue) ? nValue : 0m;
        }

        internal static string? NullIfEmpty(string? sValue)
        {
            return string.IsNullOrWhiteSpace(sValue) ? null : sValue.Trim();
        }
    }

    /// <summary>
    /// Parses a GST portal GSTR-2B (purchase / ITC) JSON file.
    /// Supports the portal docdata shape and a simple docs[] template used by
    /// test fixtures. No database writes.
    /// </summary>
    public static class Gstr2BParser
    {
        public const string ParserVersion = "GSTR2B-1.0";

        public static List<ReconGstDoc> Parse(string sJson, string sOurGstin, string sReturnPeriod, out List<string> aErrors)
        {
            aErrors = new List<string>();
            var aDocuments = new List<ReconGstDoc>();

            JObject oRoot;
            try
            {
                oRoot = JObject.Parse(sJson);
            }
            catch (Exception oException)
            {
                aErrors.Add("The file is not valid JSON: " + oException.Message);
                return aDocuments;
            }

            JObject oData = oRoot["data"] as JObject ?? oRoot;
            JObject oDocData = oData["docdata"] as JObject ?? oData;

            string sGstin = Gstr1Parser.GetString(oData, "rtin");
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = Gstr1Parser.GetString(oData, "gstin");
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = Gstr1Parser.GetString(oRoot, "gstin");
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = sOurGstin;

            string sPeriod = Gstr1Parser.GetReturnPeriod(Gstr1Parser.GetString(oData, "ret_period"));
            if (string.IsNullOrWhiteSpace(sPeriod)) sPeriod = Gstr1Parser.GetReturnPeriod(Gstr1Parser.GetString(oData, "rtnprd"));
            if (string.IsNullOrWhiteSpace(sPeriod)) sPeriod = Gstr1Parser.GetReturnPeriod(Gstr1Parser.GetString(oData, "fp"));
            if (string.IsNullOrWhiteSpace(sPeriod)) sPeriod = sReturnPeriod;
            if (string.IsNullOrWhiteSpace(sPeriod))
            {
                aErrors.Add("Return period could not be determined. Supply 'ReturnPeriod' (yyyy-MM) or a valid 'ret_period' in the file.");
                return aDocuments;
            }

            if (oRoot["docs"] is JArray aSimpleDocs)
            {
                ReadSimpleDocs(aSimpleDocs, sGstin, sPeriod, aDocuments, aErrors);
            }
            else
            {
                ReadB2B(oDocData, "b2b", "B2B", sGstin, sPeriod, aDocuments, aErrors);
                ReadB2B(oDocData, "b2ba", "B2BA", sGstin, sPeriod, aDocuments, aErrors);
                ReadCdnr(oDocData, "cdnr", "CDNR", sGstin, sPeriod, aDocuments, aErrors);
                ReadCdnr(oDocData, "cdnra", "CDNRA", sGstin, sPeriod, aDocuments, aErrors);
            }

            if (aDocuments.Count == 0)
            {
                aErrors.Add("No GSTR-2B B2B or credit/debit note sections were found in the file.");
            }

            return aDocuments;
        }

        private static void ReadB2B(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aGroups) return;

            foreach (var oGroup in aGroups.OfType<JObject>())
            {
                string sCtin = Gstr1Parser.GetString(oGroup, "ctin");
                string sName = Gstr1Parser.GetString(oGroup, "cname");
                if (string.IsNullOrWhiteSpace(sName)) sName = Gstr1Parser.GetString(oGroup, "trdnm");

                if (oGroup["inv"] is not JArray aInvoices) continue;
                foreach (var oInvoice in aInvoices.OfType<JObject>())
                {
                    try
                    {
                        var oDoc = Gstr1Parser.BuildInvoice(oInvoice, sSection, sGstin, sPeriod, sCtin, sName);
                        ApplyItc(oDoc, oInvoice);
                        oDoc.OriginalDocNo = Gstr1Parser.NullIfEmpty(Gstr1Parser.GetString(oInvoice, "oinum"));
                        oDoc.OriginalDocDate = Gstr1Parser.ParseDate(Gstr1Parser.GetString(oInvoice, "oidt"));
                        aDocuments.Add(oDoc);
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"{sSection} invoice '{Gstr1Parser.GetString(oInvoice, "inum")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadCdnr(JObject oRoot, string sSectionKey, string sSection, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            if (oRoot[sSectionKey] is not JArray aGroups) return;

            foreach (var oGroup in aGroups.OfType<JObject>())
            {
                string sCtin = Gstr1Parser.GetString(oGroup, "ctin");
                string sName = Gstr1Parser.GetString(oGroup, "cname");
                if (string.IsNullOrWhiteSpace(sName)) sName = Gstr1Parser.GetString(oGroup, "trdnm");

                if (oGroup["nt"] is not JArray aNotes) continue;
                foreach (var oNote in aNotes.OfType<JObject>())
                {
                    try
                    {
                        string sType = Gstr1Parser.GetString(oNote, "ntty").ToUpperInvariant();
                        string sDocType = sType == "D" ? "DBN" : "CRN";
                        var oDoc = Gstr1Parser.BuildInvoice(oNote, sSection, sGstin, sPeriod, sCtin, sName,
                            Gstr1Parser.GetString(oNote, "nt_num"), Gstr1Parser.GetString(oNote, "nt_dt"), sDocType);
                        ApplyItc(oDoc, oNote);
                        oDoc.OriginalDocNo = Gstr1Parser.NullIfEmpty(Gstr1Parser.GetString(oNote, "oinum"));
                        oDoc.OriginalDocDate = Gstr1Parser.ParseDate(Gstr1Parser.GetString(oNote, "oidt"));
                        aDocuments.Add(oDoc);
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add($"{sSection} note '{Gstr1Parser.GetString(oNote, "nt_num")}' skipped: {oException.Message}");
                    }
                }
            }
        }

        private static void ReadSimpleDocs(JArray aDocs, string sGstin, string sPeriod,
            List<ReconGstDoc> aDocuments, List<string> aErrors)
        {
            foreach (var oRow in aDocs.OfType<JObject>())
            {
                try
                {
                    string sDocNoRaw = Gstr1Parser.GetString(oRow, "doc_no");
                    if (string.IsNullOrWhiteSpace(sDocNoRaw)) sDocNoRaw = Gstr1Parser.GetString(oRow, "inum");

                    var oDoc = new ReconGstDoc
                    {
                        Section = Gstr1Parser.GetString(oRow, "section"),
                        DocType = Gstr1Parser.GetString(oRow, "doc_type"),
                        OurGstin = sGstin,
                        ReturnPeriod = sPeriod,
                        CounterpartyGstin = Gstr1Parser.GetString(oRow, "ctin"),
                        CounterpartyName = Gstr1Parser.GetString(oRow, "cname"),
                        DocNoRaw = sDocNoRaw,
                        DocDate = Gstr1Parser.ParseDate(Gstr1Parser.GetString(oRow, "doc_date")),
                        PlaceOfSupply = Gstr1Parser.NullIfEmpty(Gstr1Parser.GetString(oRow, "pos")),
                        TaxableValue = Gstr1Parser.GetDecimal(oRow, "taxable_value"),
                        Igst = Gstr1Parser.GetDecimal(oRow, "igst"),
                        Cgst = Gstr1Parser.GetDecimal(oRow, "cgst"),
                        Sgst = Gstr1Parser.GetDecimal(oRow, "sgst"),
                        Cess = Gstr1Parser.GetDecimal(oRow, "cess"),
                        InvoiceValue = Gstr1Parser.GetDecimal(oRow, "invoice_value"),
                        ItcAvailable = GetBool(oRow, "itc_available"),
                        ItcEligibility = GetBool(oRow, "reversal") == true ? "REVERSED" : null,
                        RawJson = oRow.ToString(Formatting.None)
                    };

                    if (string.IsNullOrWhiteSpace(oDoc.Section)) oDoc.Section = "B2B";
                    if (string.IsNullOrWhiteSpace(oDoc.DocType)) oDoc.DocType = "INV";
                    if (oDoc.DocDate == null) oDoc.DocDate = Gstr1Parser.ParseDate(sPeriod + "-01");

                    if (oRow["lines"] is JArray aLines && aLines.Count > 0)
                    {
                        int nLine = 0;
                        foreach (var oLineRow in aLines.OfType<JObject>())
                        {
                            nLine++;
                            var oLine = new ReconGstDocLine
                            {
                                LineNo = nLine,
                                GstRate = TryDecimal(oLineRow, "gst_rate"),
                                TaxableValue = Gstr1Parser.GetDecimal(oLineRow, "taxable_value"),
                                Igst = Gstr1Parser.GetDecimal(oLineRow, "igst"),
                                Cgst = Gstr1Parser.GetDecimal(oLineRow, "cgst"),
                                Sgst = Gstr1Parser.GetDecimal(oLineRow, "sgst"),
                                Cess = Gstr1Parser.GetDecimal(oLineRow, "cess"),
                                HsnSac = Gstr1Parser.NullIfEmpty(Gstr1Parser.GetString(oLineRow, "hsn_sac")),
                                RawJson = oLineRow.ToString(Formatting.None)
                            };
                            oDoc.Lines.Add(oLine);
                            oDoc.TaxableValue += oLine.TaxableValue;
                            oDoc.Igst += oLine.Igst;
                            oDoc.Cgst += oLine.Cgst;
                            oDoc.Sgst += oLine.Sgst;
                            oDoc.Cess += oLine.Cess;
                        }
                    }

                    if (oDoc.InvoiceValue == 0)
                        oDoc.InvoiceValue = oDoc.TaxableValue + oDoc.Igst + oDoc.Cgst + oDoc.Sgst + oDoc.Cess;
                    if (string.IsNullOrWhiteSpace(oDoc.DocNoRaw))
                        throw new InvalidOperationException("Document number is empty.");

                    oDoc.DocNo = Gstr1Parser.NormalizeDocNo(oDoc.DocNoRaw);
                    aDocuments.Add(oDoc);
                }
                catch (Exception oException)
                {
                    aErrors.Add("GSTR-2B fixture row skipped: " + oException.Message);
                }
            }
        }

        private static void ApplyItc(ReconGstDoc oDoc, JObject oInvoice)
        {
            bool? lItcAvailable = GetBool(oInvoice, "itcavl");
            if (lItcAvailable == null && oInvoice["itc_avl"] is JArray aAvailable && aAvailable.Count > 0)
                lItcAvailable = true;
            oDoc.ItcAvailable = lItcAvailable;
            if (lItcAvailable == false)
                oDoc.ItcEligibility = "INELIGIBLE";

            bool? lReversed = GetBool(oInvoice, "rev");
            if (lReversed == null && oInvoice["itc_rev"] is JArray aReversed && aReversed.Count > 0)
                lReversed = true;
            if (lReversed == true) oDoc.ItcEligibility = "REVERSED";

            string sEligibility = Gstr1Parser.GetString(oInvoice, "itc_elig");
            if (string.IsNullOrWhiteSpace(sEligibility)) sEligibility = Gstr1Parser.GetString(oInvoice, "itc_eligibility");
            if (!string.IsNullOrWhiteSpace(sEligibility))
                oDoc.ItcEligibility = sEligibility.Trim().ToUpperInvariant();
        }

        private static bool? GetBool(JObject oObject, string sName)
        {
            var oToken = oObject[sName];
            if (oToken == null || oToken.Type == JTokenType.Null) return null;
            if (oToken.Type == JTokenType.Boolean) return oToken.Value<bool>();
            string sValue = oToken.ToString().Trim().ToUpperInvariant();
            if (sValue == "Y" || sValue == "YES" || sValue == "TRUE" || sValue == "1") return true;
            if (sValue == "N" || sValue == "NO" || sValue == "FALSE" || sValue == "0") return false;
            return null;
        }

        private static decimal? TryDecimal(JObject oObject, string sName)
        {
            var oToken = oObject[sName];
            if (oToken == null || oToken.Type == JTokenType.Null) return null;
            return decimal.TryParse(oToken.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out decimal nValue)
                ? nValue
                : (decimal?)null;
        }
    }

    /// <summary>
    /// Parses a GSTR-3B file. Supports a simple row template and the common
    /// portal keys (sup_details / itc_elg / tx_pmt). No invoice-level data.
    /// </summary>
    public static class Gstr3BParser
    {
        public const string ParserVersion = "GSTR3B-1.0";

        public static List<ReconGstr3BRow> Parse(string sJson, string sReturnPeriod, out List<string> aErrors)
        {
            aErrors = new List<string>();
            var aRows = new List<ReconGstr3BRow>();

            JToken oRoot;
            try
            {
                oRoot = JToken.Parse(sJson);
            }
            catch (Exception oException)
            {
                aErrors.Add("The file is not valid JSON: " + oException.Message);
                return aRows;
            }

            JArray? aInputRows = oRoot as JArray;
            if (aInputRows == null && oRoot is JObject oObject)
            {
                aInputRows = oObject["rows"] as JArray
                    ?? oObject["data"] as JArray
                    ?? (oObject["3b"] as JObject)?["rows"] as JArray;
            }

            if (aInputRows != null)
            {
                foreach (var oRow in aInputRows.OfType<JObject>())
                {
                    try
                    {
                        aRows.Add(new ReconGstr3BRow
                        {
                            TableNo = FirstNonEmpty(GetString(oRow, "table_no"), GetString(oRow, "table"), GetString(oRow, "tab")),
                            Description = GetString(oRow, "description"),
                            TaxableValue = GetDecimal(oRow, "taxable_value", "txval"),
                            Igst = GetDecimal(oRow, "igst", "iamt"),
                            Cgst = GetDecimal(oRow, "cgst", "camt"),
                            Sgst = GetDecimal(oRow, "sgst", "samt"),
                            Cess = GetDecimal(oRow, "cess", "csamt"),
                            ItcAvailable = GetNullableDecimal(oRow, "itc_available"),
                            ItcReversed = GetNullableDecimal(oRow, "itc_reversed"),
                            ItcNet = GetNullableDecimal(oRow, "itc_net"),
                            PaidCash = GetNullableDecimal(oRow, "paid_cash"),
                            PaidCredit = GetNullableDecimal(oRow, "paid_credit"),
                            RawJson = oRow.ToString(Formatting.None)
                        });
                    }
                    catch (Exception oException)
                    {
                        aErrors.Add("3B row skipped: " + oException.Message);
                    }
                }
            }
            else if (oRoot is JObject oPortal)
            {
                var oSup = oPortal["sup_details"] as JObject;
                if (oSup != null)
                {
                    AddPortalRow(aRows, "3.1(a)", "Outward taxable supplies", oSup["osup_det"] as JObject);
                    AddPortalRow(aRows, "3.1(b)", "Zero-rated outward supplies", oSup["osup_zero"] as JObject);
                    AddPortalRow(aRows, "3.1(c)", "Nil/exempt outward supplies", oSup["osup_nil_exmp"] as JObject);
                    AddPortalRow(aRows, "3.1(d)", "Inward supplies liable to reverse charge", oSup["isup_rev"] as JObject);
                    AddPortalRow(aRows, "3.1(e)", "Non-GST outward supplies", oSup["osup_nongst"] as JObject);
                }

                var oItc = oPortal["itc_elg"] as JObject;
                if (oItc != null)
                {
                    AddItcRows(aRows, oItc["itc_avl"] as JArray, "4A");
                    AddItcRows(aRows, oItc["itc_rev"] as JArray, "4B");
                    AddItcRows(aRows, oItc["itc_inelg"] as JArray, "4D");
                    if (oItc["itc_net"] is JObject oNet)
                    {
                        aRows.Add(new ReconGstr3BRow
                        {
                            TableNo = "4C",
                            Description = "Net ITC available",
                            ItcAvailable = GetNullableDecimal(oNet, "iamt"),
                            ItcReversed = null,
                            ItcNet = GetNullableDecimal(oNet, "iamt"),
                            RawJson = oNet.ToString(Formatting.None)
                        });
                    }
                }
            }

            if (aRows.Count == 0)
            {
                aErrors.Add("No GSTR-3B rows were found. Supply a 'rows' array or a portal GSTR-3B JSON.");
            }

            return aRows;
        }

        private static void AddPortalRow(List<ReconGstr3BRow> aRows, string sTable, string sDescription, JObject? oSource)
        {
            if (oSource == null) return;
            aRows.Add(new ReconGstr3BRow
            {
                TableNo = sTable,
                Description = sDescription,
                TaxableValue = GetDecimal(oSource, "txval"),
                Igst = GetDecimal(oSource, "iamt"),
                Cgst = GetDecimal(oSource, "camt"),
                Sgst = GetDecimal(oSource, "samt"),
                Cess = GetDecimal(oSource, "csamt"),
                RawJson = oSource.ToString(Formatting.None)
            });
        }

        private static void AddItcRows(List<ReconGstr3BRow> aRows, JArray? aItems, string sPrefix)
        {
            if (aItems == null) return;
            int nIndex = 0;
            foreach (var oItem in aItems.OfType<JObject>())
            {
                nIndex++;
                decimal nIgst = GetDecimal(oItem, "iamt");
                decimal nCgst = GetDecimal(oItem, "camt");
                decimal nSgst = GetDecimal(oItem, "samt");
                decimal nCess = GetDecimal(oItem, "csamt");
                aRows.Add(new ReconGstr3BRow
                {
                    TableNo = $"{sPrefix}({nIndex})",
                    Description = GetString(oItem, "ty"),
                    Igst = nIgst,
                    Cgst = nCgst,
                    Sgst = nSgst,
                    Cess = nCess,
                    ItcAvailable = sPrefix == "4A" ? nIgst + nCgst + nSgst + nCess : null,
                    ItcReversed = sPrefix == "4B" ? nIgst + nCgst + nSgst + nCess : null,
                    RawJson = oItem.ToString(Formatting.None)
                });
            }
        }

        internal static string GetString(JObject oObject, string sName)
        {
            return oObject[sName]?.Type == JTokenType.Null ? "" : (oObject[sName]?.ToString() ?? "");
        }

        private static decimal GetDecimal(JObject oObject, params string[] aNames)
        {
            foreach (string sName in aNames)
            {
                var oToken = oObject[sName];
                if (oToken == null || oToken.Type == JTokenType.Null) continue;
                if (decimal.TryParse(oToken.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out decimal nValue))
                    return nValue;
            }
            return 0m;
        }

        private static decimal? GetNullableDecimal(JObject oObject, string sName)
        {
            var oToken = oObject[sName];
            if (oToken == null || oToken.Type == JTokenType.Null) return null;
            return decimal.TryParse(oToken.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out decimal nValue) ? nValue : null;
        }

        private static string FirstNonEmpty(params string[] aValues)
        {
            return aValues.FirstOrDefault(v => !string.IsNullOrWhiteSpace(v)) ?? "";
        }
    }
}
