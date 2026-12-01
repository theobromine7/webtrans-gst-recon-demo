
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using PdfSharpCore.Pdf;
using PdfSharpCore.Pdf.IO;
using System;
using System.Collections.Generic;
using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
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


    public class WaRecipient
    {
        public string LrNo { get; set; }
        public string MobileNo { get; set; }
    }

    public class WaRecipientResult
    {
        public string LrNo { get; set; }
        public string MobileNo { get; set; }
        public bool Success { get; set; }
        public string Message { get; set; }
    }


    public static class WhatsAppService
    {
        private static readonly HttpClient _http =
            new HttpClient { Timeout = TimeSpan.FromSeconds(90) };

        // Main entry point.
        // Retrieves the supplied PDFs, merges them, uploads the merged PDF,
        // and sends one approved WhatsApp template message.
        public static bool ProcessLrWhatsApp( IConfiguration configuration, string lrNo, string mobileNo, string message, List<WaFile> files)
         {
            if (configuration == null) throw new ArgumentNullException(nameof(configuration));

            if (string.IsNullOrWhiteSpace(lrNo)) throw new ArgumentException("LR No is required.");

            if (files == null || files.Count == 0) throw new ArgumentException( "At least one PDF document is required.");

            var sender = new WhatsAppSender(configuration);

            if (files.Count > sender.MaxFiles)
            {
                throw new ArgumentException(
                    "A maximum of " + sender.MaxFiles +
                    " documents is allowed.");
            }

            string phone = sender.NormalizePhone(mobileNo);

            // Step 1: Merge all supplied PDFs.
            byte[] merged = sender.MergePdfs(files);

            string fileName ="LR_" + SafeName(lrNo) + ".pdf";

            // Step 2: Upload merged PDF to GreenSMS.
            string mediaId = sender.UploadMedia( merged, fileName);

            // Step 3: Send one approved WhatsApp template message.
            return sender.Send( phone, lrNo, message, mediaId, fileName);
        }



        public static List<WaRecipientResult> ProcessBulkLrWhatsApp(
            IConfiguration configuration,
            List<WaRecipient> recipients,
            string message,
            List<WaFile> files)
        {
            if (configuration == null)
                throw new ArgumentNullException(nameof(configuration));

            if (recipients == null || recipients.Count == 0)
                throw new ArgumentException(
                    "At least one LR recipient is required."
                );

            if (files == null || files.Count == 0)
                throw new ArgumentException(
                    "At least one PDF document is required."
                );

            var sender = new WhatsAppSender(configuration);

            if (files.Count > sender.MaxFiles)
            {
                throw new ArgumentException(
                    $"Maximum {sender.MaxFiles} PDF documents are allowed."
                );
            }

            var results = new List<WaRecipientResult>();

            var validRecipients =
                new List<(WaRecipient Recipient, string Phone)>();

            // Validate each recipient before uploading the common PDF.
            foreach (var recipient in recipients)
            {
                if (recipient == null)
                {
                    results.Add(new WaRecipientResult
                    {
                        Success = false,
                        Message = "Recipient information is missing."
                    });

                    continue;
                }

                if (string.IsNullOrWhiteSpace(recipient.LrNo))
                {
                    results.Add(new WaRecipientResult
                    {
                        MobileNo = recipient.MobileNo ?? string.Empty,
                        Success = false,
                        Message = "LR No is missing."
                    });

                    continue;
                }

                if (string.IsNullOrWhiteSpace(recipient.MobileNo))
                {
                    results.Add(new WaRecipientResult
                    {
                        LrNo = recipient.LrNo,
                        Success = false,
                        Message = "Mobile number is missing."
                    });

                    continue;
                }

                try
                {
                    string phone = sender.NormalizePhone(recipient.MobileNo);

                    validRecipients.Add((recipient, phone));
                }
                catch (Exception ex)
                {
                    results.Add(new WaRecipientResult
                    {
                        LrNo = recipient.LrNo,
                        MobileNo = recipient.MobileNo,
                        Success = false,
                        Message = ex.Message
                    });
                }
            }

            // Do not upload anything if no recipient has a valid number.
            if (validRecipients.Count == 0)
            {
                return results;
            }

            // Merge the common PDFs only once.
            byte[] mergedPdf = sender.MergePdfs(files);

            string fileName =
                "ContainerOffloading_" +
                DateTime.UtcNow.ToString("yyyyMMddHHmmssfff") +
                ".pdf";

            // Upload once and reuse the same WhatsApp media ID.
            string mediaId = sender.UploadMedia(
                mergedPdf,
                fileName
            );

            // Send a separate WhatsApp message to each valid recipient.
            foreach (var item in validRecipients)
            {
                var recipientResult = new WaRecipientResult
                {
                    LrNo = item.Recipient.LrNo,
                    MobileNo = item.Recipient.MobileNo,
                    Success = false
                };

                try
                {
                    bool sent = sender.Send(
                        item.Phone,
                        item.Recipient.LrNo,
                        message,
                        mediaId,
                        fileName
                    );

                    recipientResult.Success = sent;

                    recipientResult.Message = sent
                        ? "WhatsApp message accepted by the provider."
                        : "WhatsApp message was not accepted by the provider.";
                }
                catch (Exception ex)
                {
                    recipientResult.Success = false;
                    recipientResult.Message = ex.Message;

                    System.Diagnostics.Debug.WriteLine(
                        $"Bulk WhatsApp failed for LR {item.Recipient.LrNo}: {ex}"
                    );
                }

                results.Add(recipientResult);
            }

            return results;
        }



        private static string SafeName(string n)
        {
            n = string.IsNullOrWhiteSpace(n) ? "document": n;

            foreach (char c in Path.GetInvalidFileNameChars()) n = n.Replace(c, '_');

            return n.Length > 60 ? n.Substring(0, 60): n;
        }

        private class WhatsAppSender
        {
            private readonly string _baseUrl;
            private readonly string _version;
            private readonly string _phoneNumberId;
            private readonly string _token;

            private readonly string _template;
            private readonly string _lang;
            private readonly string _uploadPath;

            private readonly long _maxFileBytes;
            private readonly long _maxTotalBytes;

            public int MaxFiles { get; }

            public WhatsAppSender(IConfiguration config)
            {
                var s = config.GetSection("WhatsAppSettings");

                _baseUrl = (s["BaseUrl"] ?? "").TrimEnd('/');
                _version = s["Version"];
                _phoneNumberId = s["PhoneNumberId"];
                _token = s["AccessToken"];
                _template = s["TemplateName"];

                _lang = string.IsNullOrWhiteSpace(s["LanguageCode"])
                    ? "en"
                    : s["LanguageCode"];

                _uploadPath = string.IsNullOrWhiteSpace(
                    s["MediaUploadPath"])
                    ? "{version}/{phoneNumberId}/media"
                    : s["MediaUploadPath"];

                int maxFileMB;
                int maxTotalMB;
                int maxFiles;

                if (!int.TryParse(s["MaxFileSizeMB"], out maxFileMB))
                    maxFileMB = 5;

                if (!int.TryParse(s["MaxTotalSizeMB"], out maxTotalMB))
                    maxTotalMB = 15;

                if (!int.TryParse(s["MaxFiles"], out maxFiles))
                    maxFiles = 10;

                if (maxFileMB <= 0 ||
                    maxTotalMB <= 0 ||
                    maxFiles <= 0)
                {
                    throw new Exception(
                        "WhatsApp file size and file count settings must be greater than zero.");
                }

                _maxFileBytes =
                    (long)maxFileMB * 1024 * 1024;

                _maxTotalBytes =
                    (long)maxTotalMB * 1024 * 1024;

                MaxFiles = maxFiles;

                if (string.IsNullOrWhiteSpace(_baseUrl) ||
                    string.IsNullOrWhiteSpace(_version) ||
                    string.IsNullOrWhiteSpace(_phoneNumberId) ||
                    string.IsNullOrWhiteSpace(_token) ||
                    string.IsNullOrWhiteSpace(_template))
                {
                    throw new Exception(
                        "WhatsAppSettings is not fully configured " +
                        "(BaseUrl/Version/PhoneNumberId/AccessToken/TemplateName).");
                }

                if (!Regex.IsMatch(_version ?? string.Empty, @"^V\d+(\.\d+)?$", RegexOptions.IgnoreCase))
                {
                    throw new Exception("Invalid WhatsApp API Version. Expected format: v1");
                }

                if (!Uri.TryCreate(
                    _baseUrl,
                    UriKind.Absolute,
                    out Uri baseUri) ||
                    baseUri.Scheme != Uri.UriSchemeHttps)
                {
                    throw new Exception(
                        "WhatsApp BaseUrl must be a valid HTTPS URL.");
                }

                if (_uploadPath.Contains(".."))
                {
                    throw new Exception(
                        "Invalid WhatsApp MediaUploadPath.");
                }
            }

            // Normalizes Indian mobile numbers into 91XXXXXXXXXX.
            public string NormalizePhone(string raw)
            {
                string digits = Regex.Replace(raw ?? "", @"\D", "");

                if (digits.Length == 11 && digits.StartsWith("0"))
                    digits = digits.Substring(1);

                if (digits.Length == 10)
                    digits = "91" + digits;

                if (digits.Length != 12 ||
                    !digits.StartsWith("91"))
                {
                    throw new Exception(
                        "Invalid Indian mobile number: " + raw);
                }

                return digits;
            }

            // Validates and merges all supplied PDF files.
            public byte[] MergePdfs(List<WaFile> files)
            {
                if (files == null || files.Count == 0)
                {
                    throw new ArgumentException(
                        "At least one PDF document is required.");
                }

                using (var output = new PdfDocument())
                {
                    long total = 0;

                    foreach (var f in files)
                    {
                        string name = f?.FileName ?? "";
                        string b64 = f?.FileBase64 ?? "";

                        if (string.IsNullOrWhiteSpace(name) ||
                            !name.EndsWith(
                                ".pdf",
                                StringComparison.OrdinalIgnoreCase))
                        {
                            throw new Exception(
                                "'" + name +
                                "' is not a PDF. Only PDF files are allowed.");
                        }

                        if (string.IsNullOrWhiteSpace(b64))
                        {
                            throw new Exception(
                                "'" + name + "' has no file content.");
                        }

                        int comma = b64.IndexOf(',');

                        if (b64.StartsWith(
                            "data:",
                            StringComparison.OrdinalIgnoreCase) &&
                            comma >= 0)
                        {
                            b64 = b64.Substring(comma + 1);
                        }

                        byte[] bytes;

                        try
                        {
                            bytes = Convert.FromBase64String(b64);
                        }
                        catch (FormatException)
                        {
                            throw new Exception(
                                "'" + name +
                                "' is not a valid Base64 file.");
                        }

                        if (bytes.Length == 0)
                        {
                            throw new Exception(
                                "'" + name + "' is empty.");
                        }

                        // Validate PDF signature.
                        if (bytes.Length < 5 ||
                            bytes[0] != 0x25 ||
                            bytes[1] != 0x50 ||
                            bytes[2] != 0x44 ||
                            bytes[3] != 0x46 ||
                            bytes[4] != 0x2D)
                        {
                            throw new Exception(
                                "'" + name +
                                "' does not contain a valid PDF signature.");
                        }

                        if (bytes.Length > _maxFileBytes)
                        {
                            throw new Exception(
                                "'" + name + "' exceeds " +
                                (_maxFileBytes / 1024 / 1024) +
                                " MB.");
                        }

                        total += bytes.Length;

                        if (total > _maxTotalBytes)
                        {
                            throw new Exception(
                                "Total size of documents exceeds " +
                                (_maxTotalBytes / 1024 / 1024) +
                                " MB.");
                        }

                        try
                        {
                            using (var inputStream =
                                new MemoryStream(bytes))
                            using (var input = PdfReader.Open(
                                inputStream,
                                PdfDocumentOpenMode.Import))
                            {
                                foreach (PdfPage page in input.Pages)
                                {
                                    output.AddPage(page);
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            throw new Exception(
                                "'" + name +
                                "' could not be merged " +
                                "(invalid or password-protected PDF): " +
                                ex.Message,
                                ex);
                        }
                    }

                    if (output.PageCount == 0)
                    {
                        throw new Exception(
                            "The merged PDF contains no pages.");
                    }

                    using (var outputStream = new MemoryStream())
                    {
                        output.Save(outputStream, false);

                        byte[] mergedBytes = outputStream.ToArray();

                        if (mergedBytes.Length == 0)
                        {
                            throw new Exception(
                                "PDF merge produced an empty document.");
                        }

                        if (mergedBytes.Length > _maxTotalBytes)
                        {
                            throw new Exception(
                                "Merged PDF exceeds the configured maximum upload size of " +
                                (_maxTotalBytes / 1024 / 1024) +
                                " MB.");
                        }

                        return mergedBytes;
                    }
                }
            }

            // Uploads the merged PDF to GreenSMS.
            // API: POST /{version}/{phoneNumberId}/media
            // Content-Type: multipart/form-data
            // File field: file
            // Returns the media ID.

            public string UploadMedia(byte[] bytes, string fileName)
            {
                if (bytes == null || bytes.Length == 0)
                    throw new ArgumentException("PDF file is empty.");

                if (string.IsNullOrWhiteSpace(fileName))
                    throw new ArgumentException("PDF filename is required.");

                if (!fileName.EndsWith(".pdf", StringComparison.OrdinalIgnoreCase))
                    throw new ArgumentException("Only PDF files can be uploaded.");

                string uploadPath = _uploadPath
                    .Replace("{version}", _version)
                    .Replace("{phoneNumberId}", _phoneNumberId)
                    .Trim('/');

                string url = _baseUrl.TrimEnd('/') + "/" + uploadPath;

                Log("WhatsApp Media Upload Started | URL: " + url
                    + " | FileName: " + fileName
                    + " | FileSize: " + bytes.Length);

                using (var form = new MultipartFormDataContent())
                using (var fileContent = new ByteArrayContent(bytes))
                {
                    fileContent.Headers.ContentType =
                        new MediaTypeHeaderValue("application/pdf");

                    // This field name matches the successful GreenSMS cURL test.
                    form.Add(fileContent, "file", fileName);

                    using (var request = new HttpRequestMessage(HttpMethod.Post, url))
                    {
                        request.Headers.Authorization =
                            new AuthenticationHeaderValue("Bearer", _token);

                        request.Content = form;

                        string responseBody = Execute(
                            request,
                            "WhatsApp media upload");

                        Log("WhatsApp Media Upload Response: " + responseBody);

                        JObject result;

                        try
                        {
                            result = JObject.Parse(responseBody);
                        }
                        catch (JsonException ex)
                        {
                            throw new Exception(
                                "Invalid WhatsApp media upload response: "
                                + responseBody,
                                ex);
                        }

                        if (result["error"] != null &&
                            result["error"].Type != JTokenType.Null)
                        {
                            throw new Exception(
                                "WhatsApp media upload rejected: "
                                + result["error"].ToString());
                        }

                        string mediaId = result["id"]?.ToString();

                        if (string.IsNullOrWhiteSpace(mediaId))
                        {
                            throw new Exception(
                                "GreenSMS did not return a media ID: "
                                + responseBody);
                        }

                        Log("WhatsApp Media Upload Successful | Media ID: " + mediaId);

                        return mediaId;
                    }
                }
            }


            // Sends the approved template with its dynamic PDF document header.
            // API: POST /{version}/{phoneNumberId}/messages


            public bool Send(
                string phone,
                string lrNo,
                string message,
                string mediaId,
                string fileName)
            {
                if (string.IsNullOrWhiteSpace(mediaId))
                {
                    throw new ArgumentException(
                        "GreenSMS media ID is required.");
                }

                if (string.IsNullOrWhiteSpace(phone))
                {
                    throw new ArgumentException(
                        "Recipient mobile number is required.");
                }

                if (string.IsNullOrWhiteSpace(fileName) ||
                    !fileName.EndsWith(".pdf", StringComparison.OrdinalIgnoreCase))
                {
                    throw new ArgumentException(
                        "A valid PDF filename is required.");
                }

                // GreenSMS template message endpoint.
                string url = _baseUrl.TrimEnd('/')
                    + "/" + _version
                    + "/" + _phoneNumberId
                    + "/messages";

                var payload = new
                {
                    messaging_product = "whatsapp",
                    recipient_type = "individual",
                    to = phone,
                    type = "template",

                    template = new
                    {
                        name = _template,

                        language = new
                        {
                            code = _lang
                        },

                        components = new object[]
                        {
                // Document header.
                new
                {
                    type = "header",

                    parameters = new object[]
                    {
                        new
                        {
                            type = "document",

                            document = new
                            {
                                // Use the ID returned by UploadMedia().
                                id = mediaId,

                                filename = fileName
                            }
                        }
                    }
                },

                // Empty body parameters, matching your Postman test.
                new
                {
                    type = "body",
                    parameters = new object[0]
                }
                        }
                    }
                };

                string requestJson = JsonConvert.SerializeObject(payload);

                Log(
                    "WhatsApp Message Request | LR: " + lrNo
                    + " | Mobile: " + phone
                    + " | Media ID: " + mediaId
                    + " | URL: " + url
                );

                using (var req = new HttpRequestMessage(HttpMethod.Post, url))
                {
                    req.Headers.Authorization =
                        new AuthenticationHeaderValue("Bearer", _token);

                    req.Content = new StringContent(
                        requestJson,
                        Encoding.UTF8,
                        "application/json");

                    string responseBody = Execute(
                        req,
                        "WhatsApp template message");

                    Log(
                        "WhatsApp Message Response | LR: "
                        + lrNo + " | Response: " + responseBody
                    );

                    JObject result;

                    try
                    {
                        result = JObject.Parse(responseBody);
                    }
                    catch (JsonException ex)
                    {
                        throw new Exception(
                            "WhatsApp API returned an invalid response: "
                            + responseBody,
                            ex);
                    }

                    if (result["error"] != null &&
                        result["error"].Type != JTokenType.Null)
                    {
                        throw new Exception(
                            "WhatsApp API reported failure: "
                            + result["error"].ToString());
                    }

                    JArray messages = result["messages"] as JArray;

                    if (messages == null ||
                        messages.Count == 0 ||
                        string.IsNullOrWhiteSpace(
                            messages[0]?["id"]?.ToString()))
                    {
                        throw new Exception(
                            "WhatsApp API did not return a message ID: "
                            + responseBody);
                    }

                    string whatsappMessageId =
                        messages[0]["id"].ToString();

                    Log(
                        "WhatsApp Message Accepted | LR: " + lrNo
                        + " | Mobile: " + phone
                        + " | WhatsApp Message ID: " + whatsappMessageId
                    );

                    return true;
                }
            }



            // Executes the HTTP request and handles provider errors.
            private string Execute(HttpRequestMessage req, string step)
            {
                try
                {
                    using (HttpResponseMessage resp = _http.SendAsync(req).GetAwaiter() .GetResult())
                    {
                        string body = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();

                        if (!resp.IsSuccessStatusCode)
                        {
                            throw new Exception( step + " rejected (" + (int)resp.StatusCode +"): " +body);
                        }

                        return body;
                    }
                }
                catch (HttpRequestException ex)
                {
                    throw new Exception(
                        step +
                        " - WhatsApp API not reachable: " +
                        ex.Message,
                        ex);
                }
                catch (TaskCanceledException ex)
                {
                    throw new Exception(
                        step +
                        " - WhatsApp API timed out.",
                        ex);
                }
            }

            // Writes service logs without interrupting the main operation.
            private static void Log(string msg)
            {
                try
                {
                    string dir = Path.Combine(
                        AppContext.BaseDirectory,
                        "LogFiles");

                    Directory.CreateDirectory(dir);

                    string logFile = Path.Combine(
                        dir,
                        "WhatsApp_" +
                        DateTime.Now.ToString("d MMM yyyy") +
                        ".txt");

                    File.AppendAllText(
                        logFile,
                        DateTime.Now.ToString("HH:mm:ss") +
                        " | " +
                        msg +
                        Environment.NewLine);
                }
                catch
                {
                    // Logging failure must not interrupt WhatsApp processing.
                }
            }
        }
    }
}
