using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Net.Mail;
using System.Text.RegularExpressions;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    public static partial class GstReconciliationDataAccess
    {
        private static readonly Regex GstinRegex = new Regex(
            "^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$",
            RegexOptions.Compiled | RegexOptions.CultureInvariant);

        private static string normaliseGstin(string? value)
        {
            if (string.IsNullOrWhiteSpace(value)) return "";
            return Regex.Replace(value.Trim().ToUpperInvariant(), @"[\s\-:]", "");
        }

        private static bool isValidGstin(string? value)
        {
            return GstinRegex.IsMatch(normaliseGstin(value));
        }

        private static string getSelectedGstin(Dictionary<string, string> oData, int nCompanyRowId)
        {
            string sGstin = normaliseGstin(get(oData, "Gstin"));
            if (string.IsNullOrWhiteSpace(sGstin)) sGstin = normaliseGstin(get(oData, "OurGstin"));
            if (!string.IsNullOrWhiteSpace(sGstin)) return sGstin;

            using var oConn = new SqlConnection(ReconConnectionString);
            oConn.Open();
            return getDefaultGstin(oConn, nCompanyRowId);
        }

        private static string getDefaultGstin(SqlConnection oConn, int nCompanyRowId)
        {
            if (hasTable(oConn, "TBL_RECON_GST_REGISTRATION"))
            {
                using var oCmd = new SqlCommand(@"
                    SELECT TOP (1) gstin
                    FROM TBL_RECON_GST_REGISTRATION
                    WHERE company2bus_acc = @nCompanyRowId AND active = 1
                    ORDER BY is_default DESC, row_id;", oConn);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                string s = oCmd.ExecuteScalar()?.ToString() ?? "";
                if (!string.IsNullOrWhiteSpace(s)) return normaliseGstin(s);
            }
            return normaliseGstin(getCompanyInfo(oConn, nCompanyRowId).Gstin);
        }

        private static List<Dictionary<string, object?>> getGstRegistrations(SqlConnection oConn, int nCompanyRowId)
        {
            if (hasTable(oConn, "TBL_RECON_GST_REGISTRATION"))
            {
                using var oCmd = new SqlCommand(@"
                    SELECT row_id AS RowId, gstin AS Gstin, ISNULL(legal_name, '') AS LegalName,
                           ISNULL(trade_name, '') AS TradeName, ISNULL(state_code, '') AS StateCode,
                           CAST(is_default AS INT) AS IsDefault, CAST(active AS INT) AS IsActive
                    FROM TBL_RECON_GST_REGISTRATION
                    WHERE company2bus_acc = @nCompanyRowId AND active = 1
                    ORDER BY is_default DESC, gstin;", oConn);
                oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                using var oReader = oCmd.ExecuteReader();
                var list = readRows(oReader);
                if (list.Count > 0) return list;
            }

            var company = getCompanyInfo(oConn, nCompanyRowId);
            var fallback = new List<Dictionary<string, object?>>();
            if (!string.IsNullOrWhiteSpace(company.Gstin))
            {
                fallback.Add(new Dictionary<string, object?>
                {
                    ["RowId"] = 0,
                    ["Gstin"] = normaliseGstin(company.Gstin),
                    ["LegalName"] = company.Name ?? "",
                    ["TradeName"] = "",
                    ["StateCode"] = company.Gstin.Length >= 2 ? company.Gstin.Substring(0, 2).ToUpperInvariant() : "",
                    ["IsDefault"] = 1,
                    ["IsActive"] = 1
                });
            }
            return fallback;
        }

        public static ApiOutputWrap saveGstReconGstin(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sGstin = normaliseGstin(get(oDataInPackets, "Gstin"));
                string sLegalName = get(oDataInPackets, "LegalName");
                string sTradeName = get(oDataInPackets, "TradeName");
                bool lDefault = string.Equals(get(oDataInPackets, "IsDefault"), "true", StringComparison.OrdinalIgnoreCase)
                                 || get(oDataInPackets, "IsDefault") == "1";
                if (!isValidGstin(sGstin))
                    throw new InvalidOperationException("Enter a valid 15-character GSTIN.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_GST_REGISTRATION"))
                    throw new InvalidOperationException("GSTIN registration table is not installed. Run TBL_RECON_GSTIN_EMAIL.sql.");

                using var oTrans = oConn.BeginTransaction();
                bool lExists = false;
                using (var oCheck = new SqlCommand(@"
                    SELECT TOP (1) row_id FROM TBL_RECON_GST_REGISTRATION
                    WHERE company2bus_acc = @nCompanyRowId AND gstin = @sGstin;", oConn, oTrans))
                {
                    oCheck.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCheck.Parameters.AddWithValue("@sGstin", sGstin);
                    lExists = oCheck.ExecuteScalar() != null;
                }

                if (!lExists)
                {
                    using var oInsert = new SqlCommand(@"
                        INSERT INTO TBL_RECON_GST_REGISTRATION
                            (company2bus_acc, gstin, legal_name, trade_name, state_code, is_default, active)
                        VALUES
                            (@nCompanyRowId, @sGstin, @sLegalName, @sTradeName, @sStateCode, @lDefault, 1);", oConn, oTrans);
                    oInsert.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oInsert.Parameters.AddWithValue("@sGstin", sGstin);
                    oInsert.Parameters.AddWithValue("@sLegalName", (object?)sLegalName ?? DBNull.Value);
                    oInsert.Parameters.AddWithValue("@sTradeName", (object?)sTradeName ?? DBNull.Value);
                    oInsert.Parameters.AddWithValue("@sStateCode", sGstin.Substring(0, 2));
                    oInsert.Parameters.AddWithValue("@lDefault", lDefault);
                    oInsert.ExecuteNonQuery();
                }
                else
                {
                    using var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_GST_REGISTRATION
                        SET legal_name = COALESCE(NULLIF(@sLegalName, ''), legal_name),
                            trade_name = COALESCE(NULLIF(@sTradeName, ''), trade_name),
                            state_code = @sStateCode,
                            is_default = CASE WHEN @lDefault = 1 THEN 1 ELSE is_default END,
                            active = 1,
                            modify_date = SYSUTCDATETIME()
                        WHERE company2bus_acc = @nCompanyRowId AND gstin = @sGstin;", oConn, oTrans);
                    oUpdate.Parameters.AddWithValue("@sLegalName", sLegalName ?? "");
                    oUpdate.Parameters.AddWithValue("@sTradeName", sTradeName ?? "");
                    oUpdate.Parameters.AddWithValue("@sStateCode", sGstin.Substring(0, 2));
                    oUpdate.Parameters.AddWithValue("@lDefault", lDefault);
                    oUpdate.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oUpdate.Parameters.AddWithValue("@sGstin", sGstin);
                    oUpdate.ExecuteNonQuery();
                }

                if (lDefault)
                {
                    using var oReset = new SqlCommand(@"
                        UPDATE TBL_RECON_GST_REGISTRATION
                        SET is_default = CASE WHEN gstin = @sGstin THEN 1 ELSE 0 END,
                            modify_date = SYSUTCDATETIME()
                        WHERE company2bus_acc = @nCompanyRowId;", oConn, oTrans);
                    oReset.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oReset.Parameters.AddWithValue("@sGstin", sGstin);
                    oReset.ExecuteNonQuery();
                }
                else
                {
                    using var oEnsure = new SqlCommand(@"
                        IF NOT EXISTS (SELECT 1 FROM TBL_RECON_GST_REGISTRATION WHERE company2bus_acc = @nCompanyRowId AND is_default = 1 AND active = 1)
                        UPDATE TBL_RECON_GST_REGISTRATION SET is_default = 1
                        WHERE company2bus_acc = @nCompanyRowId AND gstin = @sGstin;", oConn, oTrans);
                    oEnsure.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oEnsure.Parameters.AddWithValue("@sGstin", sGstin);
                    oEnsure.ExecuteNonQuery();
                }
                oTrans.Commit();

                oRetData["Gstin"] = sGstin;
                oRetData["GstinList"] = JsonConvert.SerializeObject(getGstRegistrations(oConn, nCompanyRowId));
                oRetData["StatusMsg"] = "GSTIN saved.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - save GSTIN", oRetData);
            }
        }

        public static ApiOutputWrap saveGstReconVendorContact(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                string sSupplierGstin = normaliseGstin(get(oDataInPackets, "SupplierGstin"));
                if (string.IsNullOrWhiteSpace(sSupplierGstin))
                    throw new InvalidOperationException("Supplier GSTIN is required.");
                string sEmailTo = get(oDataInPackets, "EmailTo").Trim();
                string sEmailCc = get(oDataInPackets, "EmailCc").Trim();
                ValidateEmailList(sEmailTo, "Email To");
                ValidateEmailList(sEmailCc, "Email CC");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_VENDOR_CONTACT"))
                    throw new InvalidOperationException("Vendor contact table is not installed. Run TBL_RECON_GSTIN_EMAIL.sql.");

                bool lExists = false;
                using (var oRead = new SqlCommand(@"
                    SELECT TOP (1) row_id FROM TBL_RECON_VENDOR_CONTACT
                    WHERE company2bus_acc = @nCompanyRowId AND supplier_gstin = @sSupplierGstin;", oConn))
                {
                    oRead.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oRead.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    lExists = oRead.ExecuteScalar() != null;
                }

                if (lExists)
                {
                    using var oUpdate = new SqlCommand(@"
                        UPDATE TBL_RECON_VENDOR_CONTACT
                        SET supplier_name = COALESCE(NULLIF(@sSupplierName, ''), supplier_name),
                            contact_name = @sContactName,
                            email_to = @sEmailTo,
                            email_cc = @sEmailCc,
                            active = 1,
                            modify_date = SYSUTCDATETIME()
                        WHERE company2bus_acc = @nCompanyRowId AND supplier_gstin = @sSupplierGstin;", oConn);
                    BindContactParameters(oUpdate, nCompanyRowId, sSupplierGstin, oDataInPackets, sEmailTo, sEmailCc);
                    oUpdate.ExecuteNonQuery();
                }
                else
                {
                    using var oInsert = new SqlCommand(@"
                        INSERT INTO TBL_RECON_VENDOR_CONTACT
                            (company2bus_acc, supplier_gstin, supplier_name, contact_name, email_to, email_cc, active)
                        VALUES
                            (@nCompanyRowId, @sSupplierGstin, @sSupplierName, @sContactName, @sEmailTo, @sEmailCc, 1);", oConn);
                    BindContactParameters(oInsert, nCompanyRowId, sSupplierGstin, oDataInPackets, sEmailTo, sEmailCc);
                    oInsert.ExecuteNonQuery();
                }

                oRetData["SupplierGstin"] = sSupplierGstin;
                oRetData["EmailTo"] = sEmailTo;
                oRetData["EmailCc"] = sEmailCc;
                oRetData["StatusMsg"] = "Vendor email contact saved.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - save vendor contact", oRetData);
            }
        }

        private static void BindContactParameters(SqlCommand oCmd, int nCompanyRowId, string sSupplierGstin,
            Dictionary<string, string> oData, string sEmailTo, string sEmailCc)
        {
            oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
            oCmd.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
            oCmd.Parameters.AddWithValue("@sSupplierName", get(oData, "SupplierName"));
            oCmd.Parameters.AddWithValue("@sContactName", get(oData, "ContactName"));
            oCmd.Parameters.AddWithValue("@sEmailTo", sEmailTo);
            oCmd.Parameters.AddWithValue("@sEmailCc", sEmailCc);
        }

        private static void ValidateEmailList(string value, string label)
        {
            if (string.IsNullOrWhiteSpace(value)) return;
            foreach (string part in value.Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string s = part.Trim();
                if (s.Length == 0) continue;
                try { _ = new MailAddress(s); }
                catch { throw new InvalidOperationException($"{label} contains an invalid email address: {s}"); }
            }
        }

        public static ApiOutputWrap getGstReconEmailProviderStatus(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            var oRetData = new Dictionary<string, string>();
            oRetData["EmailProvider"] = JsonConvert.SerializeObject(ReconEmailService.GetStatus());
            return success(oRetData);
        }

        public static ApiOutputWrap previewGstReconMissing2BEmail(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            return processMissing2BEmail(oDataInPackets, oCoreSessionData, false);
        }

        public static ApiOutputWrap sendGstReconMissing2BEmail(Dictionary<string, string> oDataInPackets, CoreSessionData oCoreSessionData)
        {
            return processMissing2BEmail(oDataInPackets, oCoreSessionData, true);
        }

        private static ApiOutputWrap processMissing2BEmail(Dictionary<string, string> oDataInPackets,
            CoreSessionData oCoreSessionData, bool bSend)
        {
            var oRetData = new Dictionary<string, string>();
            try
            {
                int nCompanyRowId = resolveCompanyRowId(oDataInPackets, oCoreSessionData);
                int nLoginUserRowId = resolveUserRowId(oCoreSessionData);
                string sGstin = getSelectedGstin(oDataInPackets, nCompanyRowId);
                string sReturnPeriod = get(oDataInPackets, "ReturnPeriod");
                string sSupplierGstin = normaliseGstin(get(oDataInPackets, "SupplierGstin"));
                if (string.IsNullOrWhiteSpace(sReturnPeriod))
                    throw new InvalidOperationException("Return period is required.");
                if (string.IsNullOrWhiteSpace(sSupplierGstin))
                    throw new InvalidOperationException("Supplier GSTIN is required.");

                using var oConn = new SqlConnection(ReconConnectionString);
                oConn.Open();
                if (!hasTable(oConn, "TBL_RECON_EMAIL_LOG"))
                    throw new InvalidOperationException("Email log table is not installed. Run TBL_RECON_GSTIN_EMAIL.sql.");

                string sSupplierName = "";
                string sEmailTo = get(oDataInPackets, "EmailTo").Trim();
                string sEmailCc = get(oDataInPackets, "EmailCc").Trim();
                if (hasTable(oConn, "TBL_RECON_VENDOR_CONTACT"))
                {
                    using var oContact = new SqlCommand(@"
                        SELECT TOP (1) ISNULL(supplier_name, ''), ISNULL(email_to, ''), ISNULL(email_cc, '')
                        FROM TBL_RECON_VENDOR_CONTACT
                        WHERE company2bus_acc = @nCompanyRowId AND supplier_gstin = @sSupplierGstin AND active = 1;", oConn);
                    oContact.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oContact.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    using var r = oContact.ExecuteReader();
                    if (r.Read())
                    {
                        if (r.GetString(0).Trim().Length > 0) sSupplierName = r.GetString(0);
                        if (string.IsNullOrWhiteSpace(sEmailTo)) sEmailTo = r.GetString(1);
                        if (string.IsNullOrWhiteSpace(sEmailCc)) sEmailCc = r.GetString(2);
                    }
                }
                if (string.IsNullOrWhiteSpace(sEmailTo))
                    throw new InvalidOperationException($"No email address is configured for supplier GSTIN {sSupplierGstin}. Save a vendor email contact first.");
                ValidateEmailList(sEmailTo, "Email To");
                ValidateEmailList(sEmailCc, "Email CC");

                var aRows = new List<Dictionary<string, string>>();
                string sInvoiceList = "";
                using (var oCmd = new SqlCommand(@"
                    SELECT
                        COALESCE(NULLIF(b.doc_no, ''), ISNULL(b.doc_no_raw, '')) AS InvoiceNo,
                        CONVERT(VARCHAR(10), b.doc_date, 23) AS InvoiceDate,
                        ISNULL(b.taxable_value, 0) AS TaxableValue,
                        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0) AS Tax,
                        ISNULL(b.invoice_value, 0) AS InvoiceValue,
                        ISNULL(b.counterparty_name, '') AS SupplierName
                    FROM TBL_RECON_BOOK_DOC b
                    WHERE b.company2bus_acc = @nCompanyRowId
                      AND b.book_source = 'PURCHASE'
                      AND b.period = @sReturnPeriod
                      AND (@sGstin = '' OR UPPER(ISNULL(b.gstin, '')) = @sGstin)
                      AND UPPER(ISNULL(b.counterparty_gstin, '')) = @sSupplierGstin
                      AND
                      (
                          EXISTS
                          (
                              SELECT 1 FROM TBL_RECON_GST_MATCH x
                              WHERE x.company2bus_acc = b.company2bus_acc
                                AND x.match_scope = 'BOOK_VS_GSTR2B'
                                AND x.return_period = b.period
                                AND x.book_row_id = b.row_id
                                AND x.match_status = 'MISSING_IN_GSTR2B'
                          )
                          OR
                          (
                              NOT EXISTS
                              (
                                  SELECT 1 FROM TBL_RECON_GST_MATCH x
                                  WHERE x.company2bus_acc = b.company2bus_acc
                                    AND x.match_scope = 'BOOK_VS_GSTR2B'
                                    AND x.return_period = b.period
                                    AND x.book_row_id = b.row_id
                              )
                              AND EXISTS
                              (
                                  SELECT 1 FROM TBL_RECON_GST_MATCH m2
                                  WHERE m2.company2bus_acc = @nCompanyRowId
                                    AND m2.match_scope = 'BOOK_VS_GSTR2B'
                                    AND m2.match_status = 'MISSING_IN_GSTR2B'
                                    AND m2.match_type = 'AUTO_AGGREGATE'
                                    AND m2.return_period = @sReturnPeriod
                                    AND (@sGstin = '' OR ISNULL(m2.our_gstin, '') = @sGstin)
                                    AND UPPER(ISNULL(m2.counterparty_gstin, '')) = @sSupplierGstin
                              )
                          )
                      )
                    ORDER BY b.doc_date, b.doc_no;", oConn))
                {
                    oCmd.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oCmd.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oCmd.Parameters.AddWithValue("@sGstin", sGstin ?? "");
                    oCmd.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    using var r = oCmd.ExecuteReader();
                    while (r.Read())
                    {
                        if (string.IsNullOrWhiteSpace(sSupplierName) && !r.IsDBNull(5)) sSupplierName = r.GetString(5);
                        string sNo = r.IsDBNull(0) ? "" : r.GetString(0);
                        string sDate = r.IsDBNull(1) ? "" : r.GetString(1);
                        decimal nTaxable = r.IsDBNull(2) ? 0m : r.GetDecimal(2);
                        decimal nTax = r.IsDBNull(3) ? 0m : r.GetDecimal(3);
                        decimal nValue = r.IsDBNull(4) ? 0m : r.GetDecimal(4);
                        aRows.Add(new Dictionary<string, string>
                        {
                            ["InvoiceNo"] = sNo,
                            ["InvoiceDate"] = sDate,
                            ["TaxableValue"] = nTaxable.ToString("N2", CultureInfo.InvariantCulture),
                            ["Tax"] = nTax.ToString("N2", CultureInfo.InvariantCulture),
                            ["InvoiceValue"] = nValue.ToString("N2", CultureInfo.InvariantCulture)
                        });
                    }
                }
                if (aRows.Count == 0)
                    throw new InvalidOperationException("No purchase invoices are currently marked MISSING_IN_GSTR2B for this supplier, GSTIN and period.");
                sInvoiceList = string.Join(", ", aRows.Select(x => x["InvoiceNo"]).Where(x => !string.IsNullOrWhiteSpace(x)));

                var company = getCompanyInfo(oConn, nCompanyRowId);
                string sCompanyName = !string.IsNullOrWhiteSpace(company.Name) ? company.Name : "Webtrans Client";
                string sOurGstin = string.IsNullOrWhiteSpace(sGstin) ? normaliseGstin(company.Gstin) : sGstin;
                string sSupplierLabel = string.IsNullOrWhiteSpace(sSupplierName) ? sSupplierGstin : sSupplierName;
                string sSubject = $"GSTR-2B missing invoice follow-up - {sReturnPeriod} - {sCompanyName}";
                string sBody = ReconEmailTemplate.BuildMissing2BEmail(sCompanyName, sOurGstin, sReturnPeriod,
                    sSupplierLabel, sSupplierGstin, aRows);
                var status = ReconEmailService.GetStatus();

                oRetData["SupplierGstin"] = sSupplierGstin;
                oRetData["SupplierName"] = sSupplierName;
                oRetData["EmailTo"] = sEmailTo;
                oRetData["EmailCc"] = sEmailCc;
                oRetData["Subject"] = sSubject;
                oRetData["BodyHtml"] = sBody;
                oRetData["InvoiceCount"] = aRows.Count.ToString(CultureInfo.InvariantCulture);
                oRetData["InvoiceNumbers"] = sInvoiceList;
                oRetData["Provider"] = status["Provider"];
                oRetData["ProviderConfigured"] = status["Configured"];

                if (!bSend)
                {
                    oRetData["PreviewOnly"] = "true";
                    oRetData["StatusMsg"] = $"Email preview ready for {sSupplierLabel} ({aRows.Count} missing invoice(s)).";
                    return success(oRetData);
                }

                var oSend = ReconEmailService.Send(sEmailTo, sEmailCc, sSubject, sBody);
                string sLogStatus = oSend.Success ? (oSend.Provider == "MOCK" ? "MOCK_SENT" : "SENT") : "FAILED";
                using (var oLog = new SqlCommand(@"
                    INSERT INTO TBL_RECON_EMAIL_LOG
                        (company2bus_acc, our_gstin, return_period, supplier_gstin, supplier_name,
                         email_to, email_cc, subject, template_code, invoice_count, invoice_numbers,
                         body_html, provider, status, error_message, sent_by)
                    VALUES
                        (@nCompanyRowId, @sGstin, @sReturnPeriod, @sSupplierGstin, @sSupplierName,
                         @sEmailTo, @sEmailCc, @sSubject, 'MISSING_IN_GSTR2B', @nInvoiceCount, @sInvoiceNumbers,
                         @sBodyHtml, @sProvider, @sStatus, @sErrorMessage, @nLoginUserRowId);", oConn))
                {
                    oLog.Parameters.AddWithValue("@nCompanyRowId", nCompanyRowId);
                    oLog.Parameters.AddWithValue("@sGstin", (object?)sOurGstin ?? DBNull.Value);
                    oLog.Parameters.AddWithValue("@sReturnPeriod", sReturnPeriod);
                    oLog.Parameters.AddWithValue("@sSupplierGstin", sSupplierGstin);
                    oLog.Parameters.AddWithValue("@sSupplierName", (object?)sSupplierName ?? DBNull.Value);
                    oLog.Parameters.AddWithValue("@sEmailTo", sEmailTo);
                    oLog.Parameters.AddWithValue("@sEmailCc", (object?)sEmailCc ?? DBNull.Value);
                    oLog.Parameters.AddWithValue("@sSubject", sSubject);
                    oLog.Parameters.AddWithValue("@nInvoiceCount", aRows.Count);
                    oLog.Parameters.AddWithValue("@sInvoiceNumbers", sInvoiceList);
                    oLog.Parameters.AddWithValue("@sBodyHtml", sBody);
                    oLog.Parameters.AddWithValue("@sProvider", oSend.Provider);
                    oLog.Parameters.AddWithValue("@sStatus", sLogStatus);
                    oLog.Parameters.AddWithValue("@sErrorMessage", oSend.Success ? (object)DBNull.Value : oSend.Message);
                    oLog.Parameters.AddWithValue("@nLoginUserRowId", nLoginUserRowId > 0 ? (object)nLoginUserRowId : DBNull.Value);
                    oLog.ExecuteNonQuery();
                }

                if (!oSend.Success)
                    throw new InvalidOperationException("Email could not be sent: " + oSend.Message);

                oRetData["Provider"] = oSend.Provider;
                oRetData["Status"] = sLogStatus;
                oRetData["StatusMsg"] = oSend.Provider == "MOCK"
                    ? "Mock email recorded in email log. SMTP credentials are not configured yet."
                    : "Email sent successfully.";
                return success(oRetData);
            }
            catch (Exception oException)
            {
                return ApiResult.Failed(oException, "GST reconciliation - missing 2B email", oRetData);
            }
        }
    }
}
