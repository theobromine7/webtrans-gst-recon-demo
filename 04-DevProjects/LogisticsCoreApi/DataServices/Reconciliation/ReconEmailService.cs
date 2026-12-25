using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Mail;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    public class ReconEmailSendResult
    {
        public bool Success { get; set; }
        public string Provider { get; set; } = "MOCK";
        public string Message { get; set; } = "";
    }

    /// <summary>
    /// Small email seam for reconciliation follow-ups. When SMTP environment
    /// configuration is present it sends real mail; otherwise it uses the mock
    /// provider so the complete workflow can be tested before credentials arrive.
    /// </summary>
    public static class ReconEmailService
    {
        private static string Env(string name) => Environment.GetEnvironmentVariable(name) ?? "";

        public static bool IsSmtpConfigured()
        {
            return !string.IsNullOrWhiteSpace(Env("EmailSettings__Host"))
                && !string.IsNullOrWhiteSpace(Env("EmailSettings__FromEmail"))
                && !string.IsNullOrWhiteSpace(Env("EmailSettings__Password"));
        }

        public static Dictionary<string, string> GetStatus()
        {
            bool configured = IsSmtpConfigured();
            return new Dictionary<string, string>
            {
                ["Provider"] = configured ? "SMTP" : "MOCK",
                ["Configured"] = configured ? "true" : "false",
                ["Message"] = configured
                    ? "SMTP email provider is configured from environment variables."
                    : "SMTP is not configured. Emails are recorded by the mock provider in TBL_RECON_EMAIL_LOG."
            };
        }

        public static ReconEmailSendResult Send(string to, string cc, string subject, string bodyHtml)
        {
            if (!IsSmtpConfigured())
            {
                return new ReconEmailSendResult
                {
                    Success = true,
                    Provider = "MOCK",
                    Message = "Mock email recorded. Configure EmailSettings__Host, Port, FromEmail, Password and optional DisplayName/EnableSSL to send real SMTP mail."
                };
            }

            try
            {
                string host = Env("EmailSettings__Host");
                int port = int.TryParse(Env("EmailSettings__Port"), out int p) ? p : 587;
                string from = Env("EmailSettings__FromEmail");
                string displayName = Env("EmailSettings__DisplayName");
                string password = Env("EmailSettings__Password");
                bool enableSsl = !string.Equals(Env("EmailSettings__EnableSSL"), "false", StringComparison.OrdinalIgnoreCase);

                using var mail = new MailMessage
                {
                    From = string.IsNullOrWhiteSpace(displayName) ? new MailAddress(from) : new MailAddress(from, displayName),
                    Subject = subject,
                    Body = bodyHtml,
                    IsBodyHtml = true
                };
                foreach (string addr in SplitAddresses(to)) mail.To.Add(addr);
                foreach (string addr in SplitAddresses(cc)) mail.CC.Add(addr);

                using var smtp = new SmtpClient(host, port)
                {
                    EnableSsl = enableSsl,
                    Credentials = new NetworkCredential(from, password)
                };
                smtp.Send(mail);
                return new ReconEmailSendResult { Success = true, Provider = "SMTP", Message = "Email sent via SMTP." };
            }
            catch (Exception ex)
            {
                return new ReconEmailSendResult { Success = false, Provider = "SMTP", Message = ex.Message };
            }
        }

        public static List<string> SplitAddresses(string? value)
        {
            var list = new List<string>();
            if (string.IsNullOrWhiteSpace(value)) return list;
            foreach (string part in value.Split(new[] { ',', ';' }, StringSplitOptions.RemoveEmptyEntries))
            {
                string s = part.Trim();
                if (!string.IsNullOrWhiteSpace(s)) list.Add(s);
            }
            return list;
        }
    }

    public static class ReconEmailTemplate
    {
        public static string BuildMissing2BEmail(string companyName, string ourGstin, string returnPeriod,
            string supplierName, string supplierGstin, List<Dictionary<string, string>> rows)
        {
            var sb = new System.Text.StringBuilder();
            sb.Append("<!doctype html><html><body style=\"margin:0;padding:20px;background:#f4f6f9;font-family:Arial,sans-serif;color:#1f2937;\">");
            sb.Append("<div style=\"max-width:760px;margin:0 auto;background:#ffffff;border:1px solid #e5e7eb;border-radius:10px;overflow:hidden;\">");
            sb.Append("<div style=\"background:#0b3b8c;color:#ffffff;padding:18px 24px;\"><div style=\"font-size:22px;font-weight:700;letter-spacing:.2px;\">Webtrans</div>");
            sb.Append("<div style=\"font-size:13px;opacity:.9;margin-top:2px;\">GST Reconciliation Follow-up</div></div>");
            sb.Append("<div style=\"padding:22px 24px;\">");
            sb.Append("<p style=\"margin:0 0 12px;\">Dear ").Append(E(SupplierOrFallback(supplierName, supplierGstin))).Append(",</p>");
            sb.Append("<p style=\"margin:0 0 12px;line-height:1.5;\">During GST input tax credit reconciliation for <strong>").Append(E(companyName)).Append("</strong>")
              .Append(" (GSTIN <strong>").Append(E(ourGstin)).Append("</strong>) for the return period <strong>").Append(E(returnPeriod)).Append("</strong>, ")
              .Append("the following invoice(s) recorded in our purchase books were not found in our GSTR-2B.</p>");
            sb.Append("<p style=\"margin:0 0 14px;line-height:1.5;\">Kindly check whether these invoice(s) have been reported/amended in your GSTR-1 / GSTR-1A / IFF and confirm. If already reported, please share the correct document details for reconciliation.</p>");
            sb.Append("<table style=\"width:100%;border-collapse:collapse;font-size:13px;margin:14px 0;\"><thead><tr style=\"background:#eef4ff;\">")
              .Append("<th style=\"border:1px solid #dbe4f0;padding:8px;text-align:left;\">Invoice No</th>")
              .Append("<th style=\"border:1px solid #dbe4f0;padding:8px;text-align:left;\">Invoice Date</th>")
              .Append("<th style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">Taxable Value</th>")
              .Append("<th style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">Tax</th>")
              .Append("<th style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">Invoice Value</th></tr></thead><tbody>");
            foreach (var row in rows)
            {
                sb.Append("<tr>")
                  .Append("<td style=\"border:1px solid #dbe4f0;padding:8px;\">").Append(E(row.TryGetValue("InvoiceNo", out var a) ? a : "")).Append("</td>")
                  .Append("<td style=\"border:1px solid #dbe4f0;padding:8px;\">").Append(E(row.TryGetValue("InvoiceDate", out var b) ? b : "")).Append("</td>")
                  .Append("<td style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">").Append(E(row.TryGetValue("TaxableValue", out var c) ? c : "")).Append("</td>")
                  .Append("<td style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">").Append(E(row.TryGetValue("Tax", out var d) ? d : "")).Append("</td>")
                  .Append("<td style=\"border:1px solid #dbe4f0;padding:8px;text-align:right;\">").Append(E(row.TryGetValue("InvoiceValue", out var f) ? f : "")).Append("</td>")
                  .Append("</tr>");
            }
            sb.Append("</tbody></table>");
            sb.Append("<p style=\"margin:0 0 12px;line-height:1.5;\">Please treat this as a follow-up for GST return reconciliation. You may reply to this email with the correction details or acknowledgement.</p>");
            sb.Append("<p style=\"margin:0;line-height:1.5;\">Regards,<br/><strong>").Append(E(companyName)).Append("</strong><br/>GSTIN: ").Append(E(ourGstin)).Append("</p>");
            sb.Append("</div><div style=\"padding:12px 24px;background:#f8fafc;color:#64748b;font-size:12px;\">Generated by Webtrans GST Reconciliation</div></div></body></html>");
            return sb.ToString();
        }

        private static string SupplierOrFallback(string supplierName, string supplierGstin) =>
            string.IsNullOrWhiteSpace(supplierName) ? "Supplier" : supplierName;

        private static string E(string? value) => WebUtility.HtmlEncode(value ?? "");
    }
}
