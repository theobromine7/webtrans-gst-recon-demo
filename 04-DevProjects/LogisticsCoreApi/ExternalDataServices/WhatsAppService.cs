using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using PdfSharp.Pdf;
using PdfSharp.Pdf.IO;
using System;
using System.Collections.Generic;
using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Reflection.PortableExecutable;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace LogisticsCoreApi.ExternalDataServices
{
    public class WaFile
    {
        public string FileName { get; set; }
        public string FileBase64 { get; set; }
    }

    public static class WhatsAppService
    {
        private static readonly HttpClient _http = new HttpClient { Timeout = TimeSpan.FromSeconds(90) };

        // Throws on every failure. Returns true only when the provider accepted the message.
        public static bool ProcessLrWhatsApp(IConfiguration configuration, string lrNo,
            string mobileNo, string message, List<WaFile> files)
        {
            if (string.IsNullOrWhiteSpace(lrNo))
                throw new ArgumentException("LR No is required.");
            if (files == null || files.Count == 0)
                throw new ArgumentException("At least one PDF document is required.");

            var sender = new WhatsAppSender(configuration);

            if (files.Count > sender.MaxFiles)
                throw new ArgumentException("A maximum of " + sender.MaxFiles + " documents is allowed.");

            string phone = sender.NormalizePhone(mobileNo);
            byte[] merged = sender.MergePdfs(files);
            string fileName = "LR_" + SafeName(lrNo) + ".pdf";

            string mediaId = sender.UploadMedia(merged, fileName);
            return sender.Send(phone, lrNo, message, mediaId, fileName);   // ONE template message
        }

        private static string SafeName(string n)
        {
            n = string.IsNullOrWhiteSpace(n) ? "document" : n;
            foreach (char c in Path.GetInvalidFileNameChars()) n = n.Replace(c, '_');
            return n.Length > 60 ? n.Substring(0, 60) : n;
        }

        private class WhatsAppSender
        {
            private readonly string _baseUrl, _version, _phoneNumberId, _token;
            private readonly string _template, _lang, _uploadPath;
            private readonly long _maxFileBytes, _maxTotalBytes;
            public int MaxFiles { get; }

            public WhatsAppSender(IConfiguration config)
            {
                var s = config.GetSection("WhatsAppSettings");
                _baseUrl = (s["BaseUrl"] ?? "").TrimEnd('/');
                _version = s["Version"];
                _phoneNumberId = s["PhoneNumberId"];
                _token = s["AccessToken"];
                _template = s["TemplateName"];
                _lang = string.IsNullOrWhiteSpace(s["LanguageCode"]) ? "en" : s["LanguageCode"];
                _uploadPath = string.IsNullOrWhiteSpace(s["MediaUploadPath"])
                    ? "{version}/{phoneNumberId}/media" : s["MediaUploadPath"];
                _maxFileBytes = long.Parse(string.IsNullOrWhiteSpace(s["MaxFileSizeMB"]) ? "5" : s["MaxFileSizeMB"]) * 1024 * 1024;
                _maxTotalBytes = long.Parse(string.IsNullOrWhiteSpace(s["MaxTotalSizeMB"]) ? "15" : s["MaxTotalSizeMB"]) * 1024 * 1024;
                MaxFiles = int.Parse(string.IsNullOrWhiteSpace(s["MaxFiles"]) ? "10" : s["MaxFiles"]);

                if (string.IsNullOrWhiteSpace(_baseUrl) || string.IsNullOrWhiteSpace(_version) ||
                    string.IsNullOrWhiteSpace(_phoneNumberId) || string.IsNullOrWhiteSpace(_token) ||
                    string.IsNullOrWhiteSpace(_template))
                    throw new Exception("WhatsAppSettings is not fully configured (BaseUrl/Version/PhoneNumberId/AccessToken/TemplateName).");
            }

            // Meta format: country code + number, digits only (91XXXXXXXXXX).
            public string NormalizePhone(string raw)
            {
                string digits = Regex.Replace(raw ?? "", @"\D", "");
                if (digits.Length == 11 && digits.StartsWith("0")) digits = digits.Substring(1);
                if (digits.Length == 10) digits = "91" + digits;
                if (digits.Length != 12 || !digits.StartsWith("91"))
                    throw new Exception("Invalid mobile number: " + raw);
                return digits;
            }

            // Validates every file, then merges all PDFs in the given order into one PDF.
            public byte[] MergePdfs(List<WaFile> files)
            {
                var output = new PdfDocument();
                long total = 0;

                foreach (var f in files)
                {
                    string name = f?.FileName ?? "";
                    string b64 = f?.FileBase64 ?? "";

                    if (!name.EndsWith(".pdf", StringComparison.OrdinalIgnoreCase))
                        throw new Exception("'" + name + "' is not a PDF. Only PDF files are allowed.");

                    int comma = b64.IndexOf(',');
                    if (b64.StartsWith("data:") && comma > 0) b64 = b64.Substring(comma + 1);

                    byte[] bytes;
                    try { bytes = Convert.FromBase64String(b64); }
                    catch { throw new Exception("'" + name + "' is not a valid file."); }

                    if (bytes.Length == 0) throw new Exception("'" + name + "' is empty.");
                    if (bytes.Length > _maxFileBytes)
                        throw new Exception("'" + name + "' exceeds " + (_maxFileBytes / 1024 / 1024) + " MB.");

                    total += bytes.Length;
                    if (total > _maxTotalBytes)
                        throw new Exception("Total size of documents exceeds " + (_maxTotalBytes / 1024 / 1024) + " MB.");

                    try
                    {
                        using (var ms = new MemoryStream(bytes))
                        {
                            var input = PdfReader.Open(ms, PdfDocumentOpenMode.Import);
                            foreach (PdfPage page in input.Pages)
                                output.AddPage(page);
                        }
                    }
                    catch (Exception ex)
                    {
                        throw new Exception("'" + name + "' could not be merged (invalid or password-protected PDF): " + ex.Message);
                    }
                }

                using (var outMs = new MemoryStream())
                {
                    output.Save(outMs, false);
                    return outMs.ToArray();
                }
            }

            // Uploads the merged PDF to the provider and returns the media id.
            public string UploadMedia(byte[] bytes, string fileName)
            {
                string url = _baseUrl + "/" + _uploadPath
                                .Replace("{version}", _version)
                                .Replace("{phoneNumberId}", _phoneNumberId);

                using (var form = new MultipartFormDataContent())
                {
                    form.Add(new StringContent("whatsapp"), "messaging_product");
                    form.Add(new StringContent("application/pdf"), "type");

                    var filePart = new ByteArrayContent(bytes);
                    filePart.Headers.ContentType = new MediaTypeHeaderValue("application/pdf");
                    form.Add(filePart, "file", fileName);

                    var req = new HttpRequestMessage(HttpMethod.Post, url) { Content = form };
                    req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _token);

                    string body = Execute(req, "Media upload");
                    Log("MEDIA UPLOAD | " + body);

                    string id = null;
                    try { id = JObject.Parse(body)["id"]?.ToString(); } catch (JsonException) { }
                    if (string.IsNullOrWhiteSpace(id))
                        throw new Exception("Media upload did not return a media id: " + body);
                    return id;
                }
            }

            // Sends the approved template: Document header + body variable {{1}}.
            public bool Send(string phone, string lrNo, string message, string mediaId, string fileName)
            {
                string url = _baseUrl + "/" + _version + "/" + _phoneNumberId + "/messages";

                // Template variables cannot contain new lines, tabs or 4+ consecutive spaces.
                string text = string.IsNullOrWhiteSpace(message) ? "LR " + lrNo : message;
                text = Regex.Replace(text, @"[\r\n\t]+", " ");
                text = Regex.Replace(text, @" {2,}", " ").Trim();
                if (text.Length > 300) text = text.Substring(0, 300);

                var payload = new
                {
                    messaging_product = "whatsapp",
                    to = phone,
                    type = "template",
                    template = new
                    {
                        name = _template,
                        language = new { code = _lang },
                        components = new object[]
                        {
                            new {
                                type = "header",
                                parameters = new object[] {
                                    new { type = "document", document = new { id = mediaId, filename = fileName } }
                                }
                            },
                            new {
                                type = "body",
                                parameters = new object[] { new { type = "text", text = text } }
                            }
                        }
                    }
                };

                var req = new HttpRequestMessage(HttpMethod.Post, url)
                {
                    Content = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json")
                };
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", _token);

                string body = Execute(req, "Send message");
                Log("LR " + lrNo + " -> " + phone + " | " + body);

                JObject j;
                try { j = JObject.Parse(body); }
                catch (JsonException) { throw new Exception("WhatsApp API returned an unexpected response: " + body); }

                if (j["error"] != null)
                    throw new Exception("WhatsApp API reported failure: " + body);
                if (j["messages"]?[0]?["id"] == null)
                    throw new Exception("WhatsApp API did not return a message id: " + body);

                return true;
            }

            private string Execute(HttpRequestMessage req, string step)
            {
                try
                {
                    var resp = _http.SendAsync(req).GetAwaiter().GetResult();
                    string body = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                    if (!resp.IsSuccessStatusCode)
                        throw new Exception(step + " rejected (" + (int)resp.StatusCode + "): " + body);
                    return body;
                }
                catch (HttpRequestException ex)
                {
                    throw new Exception(step + " - WhatsApp API not reachable: " + ex.Message);
                }
                catch (TaskCanceledException)
                {
                    throw new Exception(step + " - WhatsApp API timed out.");
                }
            }

            private static void Log(string msg)
            {
                try
                {
                    string dir = Path.Combine(AppContext.BaseDirectory, "LogFiles");
                    Directory.CreateDirectory(dir);
                    File.AppendAllText(Path.Combine(dir, "WhatsApp_" + DateTime.Now.ToString("d MMM yyyy") + ".txt"),
                        DateTime.Now.ToString("HH:mm:ss") + " | " + msg + Environment.NewLine);
                }
                catch { }
            }
        }
    }
}