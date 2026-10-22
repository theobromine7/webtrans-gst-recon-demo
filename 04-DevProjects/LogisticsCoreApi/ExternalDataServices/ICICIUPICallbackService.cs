using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using LogisticsCoreApi.ExternalDataModel;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.ExternalDataServices
{
    internal static class ICICIUPICallbackService
    {
        private static readonly JsonSerializerOptions JsonOptions = new JsonSerializerOptions
        {
            PropertyNameCaseInsensitive = true
        };

        internal static Dictionary<string, object> Process(
            ICICICCallbackRequest request,
            IConfiguration configuration)
        {
            string expectedService = configuration["ICICI:ExpectedService"]?.Trim() ?? string.Empty;
            string lrPrefix = configuration["ICICI:LrPrefix"]?.Trim() ?? string.Empty;
            expectedService = string.IsNullOrEmpty(expectedService) ? "NLI" : expectedService;
            lrPrefix = string.IsNullOrEmpty(lrPrefix) ? "LR_" : lrPrefix;

            ValidateEnvelope(request, expectedService);

            string clearJson = DecryptPayload(request, configuration);
            ICICIUPICallbackData callback = JsonSerializer.Deserialize<ICICIUPICallbackData>(clearJson, JsonOptions)
                ?? throw new InvalidOperationException("ICICI callback data is empty.");

            ValidateMerchant(callback, configuration);

            if (!string.Equals(callback.TxnStatus?.Trim(), "SUCCESS", StringComparison.OrdinalIgnoreCase))
            {
                return new Dictionary<string, object>
                {
                    ["IsSuccess"] = true,
                    ["Message"] = "ICICI callback acknowledged; no cash invoice was posted because the transaction was not successful.",
                    ["RequestId"] = request.requestId ?? string.Empty,
                    ["TxnStatus"] = callback.TxnStatus ?? string.Empty
                };
            }

            string lrReference = ExtractLrReference(callback.merchantTranId, lrPrefix);
            if (!decimal.TryParse(callback.PayerAmount, NumberStyles.Number, CultureInfo.InvariantCulture, out decimal payerAmount)
                || payerAmount <= 0)
            {
                throw new InvalidOperationException("ICICI callback contains an invalid PayerAmount.");
            }

            if (string.IsNullOrWhiteSpace(callback.BankRRN))
            {
                throw new InvalidOperationException("ICICI callback BankRRN is required for a successful transaction.");
            }

            DateTime? completionDate = ParseIciciDate(callback.TxnCompletionDate);
            return PostPayment(request.requestId, lrReference, callback, payerAmount, completionDate);
        }

        private static void ValidateEnvelope(ICICICCallbackRequest request, string expectedService)
        {
            if (request == null)
            {
                throw new ArgumentNullException(nameof(request));
            }

            if (!string.Equals(request.service?.Trim(), expectedService, StringComparison.OrdinalIgnoreCase))
            {
                throw new InvalidOperationException($"Invalid ICICI callback service. Expected {expectedService}.");
            }

            if (!string.Equals(request.oaepHashingAlgorithm?.Trim(), "NONE", StringComparison.OrdinalIgnoreCase))
            {
                throw new InvalidOperationException("Unsupported ICICI key hashing algorithm. Expected NONE for RSA PKCS#1 v1.5.");
            }

            if (string.IsNullOrWhiteSpace(request.encryptedKey) || string.IsNullOrWhiteSpace(request.encryptedData))
            {
                throw new InvalidOperationException("ICICI encryptedKey and encryptedData are required.");
            }
        }

        private static string DecryptPayload(ICICICCallbackRequest request, IConfiguration configuration)
        {
            byte[] encryptedKey = DecodeBase64(request.encryptedKey, "encryptedKey");
            byte[] encryptedData = DecodeBase64(request.encryptedData, "encryptedData");

            if (encryptedData.Length <= 16 || encryptedData.Length % 16 != 0)
            {
                throw new InvalidOperationException("ICICI encryptedData has an invalid AES block length.");
            }

            using RSA rsa = RSA.Create();
            ImportPrivateKey(rsa, configuration);
            byte[] aesKey = rsa.Decrypt(encryptedKey, RSAEncryptionPadding.Pkcs1);

            if (aesKey.Length != 16 && aesKey.Length != 24 && aesKey.Length != 32)
            {
                throw new InvalidOperationException("ICICI decrypted AES key must be 128, 192, or 256 bits.");
            }

            byte[] iv = new byte[16];
            Buffer.BlockCopy(encryptedData, 0, iv, 0, iv.Length);

            using Aes aes = Aes.Create();
            aes.Mode = CipherMode.CBC;
            aes.Padding = PaddingMode.PKCS7; // PKCS5 for AES is PKCS7 with a 16-byte block.
            aes.Key = aesKey;
            aes.IV = iv;

            using ICryptoTransform decryptor = aes.CreateDecryptor();
            byte[] decryptedWithIv = decryptor.TransformFinalBlock(encryptedData, 0, encryptedData.Length);
            if (decryptedWithIv.Length <= 16)
            {
                throw new InvalidOperationException("ICICI decryptedData does not contain a payload after the IV block.");
            }

            // ICICI's NLI protocol encrypts the IV-prefixed buffer and instructs clients to
            // discard the first decrypted block.
            string json = Encoding.UTF8.GetString(decryptedWithIv, 16, decryptedWithIv.Length - 16).Trim('\0', '\uFEFF', ' ', '\r', '\n', '\t');
            if (string.IsNullOrWhiteSpace(json))
            {
                throw new InvalidOperationException("ICICI decryptedData is empty.");
            }

            return json;
        }

        private static void ImportPrivateKey(RSA rsa, IConfiguration configuration)
        {
            string? pem = configuration["ICICI:PrivateKeyPem"];
            string? path = configuration["ICICI:PrivateKeyPath"];

            if (string.IsNullOrWhiteSpace(pem) && !string.IsNullOrWhiteSpace(path))
            {
                pem = File.ReadAllText(path);
            }

            if (string.IsNullOrWhiteSpace(pem))
            {
                throw new InvalidOperationException("ICICI private key is not configured. Set ICICI:PrivateKeyPem or ICICI:PrivateKeyPath.");
            }

            try
            {
                if (pem.Contains("BEGIN", StringComparison.Ordinal))
                {
                    rsa.ImportFromPem(pem);
                }
                else
                {
                    byte[] der = Convert.FromBase64String(RemoveWhitespace(pem));
                    try
                    {
                        rsa.ImportPkcs8PrivateKey(der, out _);
                    }
                    catch (CryptographicException)
                    {
                        rsa.ImportRSAPrivateKey(der, out _);
                    }
                }
            }
            catch (Exception ex) when (ex is CryptographicException || ex is FormatException)
            {
                throw new InvalidOperationException("ICICI private key configuration is invalid.", ex);
            }
        }

        private static Dictionary<string, object> PostPayment(
            string? requestId,
            string lrReference,
            ICICIUPICallbackData callback,
            decimal payerAmount,
            DateTime? completionDate)
        {
            using SqlConnection connection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand command = new SqlCommand("lgt_sp_ProcessIciciUpiLrPayment", connection)
            {
                CommandType = CommandType.StoredProcedure,
                CommandTimeout = 180
            };

            command.Parameters.Add("@LrReference", SqlDbType.VarChar, 100).Value = lrReference;
            command.Parameters.Add("@BankRRN", SqlDbType.VarChar, 100).Value = callback.BankRRN.Trim();
            command.Parameters.Add("@PayerAmount", SqlDbType.Decimal).Value = payerAmount;
            command.Parameters["@PayerAmount"].Precision = 19;
            command.Parameters["@PayerAmount"].Scale = 2;
            command.Parameters.Add("@TxnCompletionDate", SqlDbType.DateTime2).Value = completionDate.HasValue ? completionDate.Value : DBNull.Value;
            command.Parameters.Add("@PayerName", SqlDbType.NVarChar, 200).Value = DbValue(callback.PayerName);
            command.Parameters.Add("@PayerMobile", SqlDbType.VarChar, 30).Value = DbValue(callback.PayerMobile);
            command.Parameters.Add("@PayerVA", SqlDbType.VarChar, 200).Value = DbValue(callback.PayerVA);
            command.Parameters.Add("@RequestId", SqlDbType.VarChar, 100).Value = DbValue(requestId);

            connection.Open();
            using SqlDataReader reader = command.ExecuteReader();

            // Account posting invokes legacy procedures that can emit intermediate
            // result sets (for example, a generated row id in a single unnamed
            // column). Skip those and consume only this procedure's final result.
            while (!IsPaymentResult(reader))
            {
                if (!reader.NextResult())
                {
                    throw new InvalidOperationException("ICICI payment processing returned no result.");
                }
            }

            if (!reader.Read())
            {
                throw new InvalidOperationException("ICICI payment processing returned an empty result.");
            }

            return new Dictionary<string, object>
            {
                ["IsSuccess"] = true,
                ["Message"] = Convert.ToString(reader["Message"], CultureInfo.InvariantCulture) ?? "ICICI payment processed successfully.",
                ["RequestId"] = requestId ?? string.Empty,
                ["LrRowId"] = Convert.ToInt32(reader["LrRowId"], CultureInfo.InvariantCulture),
                ["LrId"] = Convert.ToString(reader["LrId"], CultureInfo.InvariantCulture) ?? string.Empty,
                ["CashInvoiceRowId"] = Convert.ToInt32(reader["CashInvoiceRowId"], CultureInfo.InvariantCulture),
                ["CashInvoiceNo"] = Convert.ToString(reader["CashInvoiceNo"], CultureInfo.InvariantCulture) ?? string.Empty,
                ["AlreadyProcessed"] = Convert.ToBoolean(reader["AlreadyProcessed"], CultureInfo.InvariantCulture),
                ["BankRRN"] = callback.BankRRN
            };
        }

        private static bool IsPaymentResult(SqlDataReader reader)
        {
            bool hasLrRowId = false;
            bool hasCashInvoiceRowId = false;
            bool hasAlreadyProcessed = false;
            bool hasMessage = false;

            for (int index = 0; index < reader.FieldCount; index++)
            {
                string columnName = reader.GetName(index);
                hasLrRowId |= string.Equals(columnName, "LrRowId", StringComparison.OrdinalIgnoreCase);
                hasCashInvoiceRowId |= string.Equals(columnName, "CashInvoiceRowId", StringComparison.OrdinalIgnoreCase);
                hasAlreadyProcessed |= string.Equals(columnName, "AlreadyProcessed", StringComparison.OrdinalIgnoreCase);
                hasMessage |= string.Equals(columnName, "Message", StringComparison.OrdinalIgnoreCase);
            }

            return hasLrRowId && hasCashInvoiceRowId && hasAlreadyProcessed && hasMessage;
        }

        private static void ValidateMerchant(ICICIUPICallbackData callback, IConfiguration configuration)
        {
            string? expectedMerchantId = configuration["ICICI:MerchantId"];
            if (!string.IsNullOrWhiteSpace(expectedMerchantId)
                && !string.Equals(callback.merchantId?.Trim(), expectedMerchantId.Trim(), StringComparison.Ordinal))
            {
                throw new InvalidOperationException("ICICI callback merchantId does not match the configured merchant.");
            }
        }

        private static string ExtractLrReference(string? merchantTranId, string lrPrefix)
        {
            string value = (merchantTranId ?? string.Empty).Trim().TrimEnd('+').Trim();
            if (!value.StartsWith(lrPrefix, StringComparison.OrdinalIgnoreCase))
            {
                throw new InvalidOperationException($"merchantTranId must start with {lrPrefix}.");
            }

            string lrReference = value.Substring(lrPrefix.Length).Trim();
            if (string.IsNullOrWhiteSpace(lrReference))
            {
                throw new InvalidOperationException($"merchantTranId does not contain an LR number after {lrPrefix}.");
            }

            return lrReference;
        }

        private static DateTime? ParseIciciDate(string? value)
        {
            if (string.IsNullOrWhiteSpace(value))
            {
                return null;
            }

            string[] formats = { "yyyyMMddHHmmss", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-ddTHH:mm:ss" };
            if (DateTime.TryParseExact(value.Trim(), formats, CultureInfo.InvariantCulture, DateTimeStyles.AssumeLocal, out DateTime result))
            {
                return result;
            }

            throw new InvalidOperationException("ICICI callback TxnCompletionDate has an invalid format.");
        }

        private static byte[] DecodeBase64(string value, string fieldName)
        {
            try
            {
                return Convert.FromBase64String(RemoveWhitespace(value));
            }
            catch (FormatException ex)
            {
                throw new InvalidOperationException($"ICICI {fieldName} is not valid Base64.", ex);
            }
        }

        private static string RemoveWhitespace(string value)
        {
            StringBuilder builder = new StringBuilder(value.Length);
            foreach (char character in value)
            {
                if (!char.IsWhiteSpace(character))
                {
                    builder.Append(character);
                }
            }

            return builder.ToString();
        }

        private static object DbValue(string? value) => string.IsNullOrWhiteSpace(value) ? DBNull.Value : value.Trim();
    }
}
