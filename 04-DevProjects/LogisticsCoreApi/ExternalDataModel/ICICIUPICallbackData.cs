using System.Text.Json.Serialization;

namespace LogisticsCoreApi.ExternalDataModel
{
    public class ICICIUPICallbackData
    {
        public string merchantId { get; set; } = string.Empty;
        public string subMerchantId { get; set; } = string.Empty;
        public string terminalId { get; set; } = string.Empty;

        [JsonPropertyName("BankRRN")]
        public string BankRRN { get; set; } = string.Empty;

        public string merchantTranId { get; set; } = string.Empty;

        [JsonPropertyName("PayerName")]
        public string PayerName { get; set; } = string.Empty;

        [JsonPropertyName("PayerMobile")]
        public string PayerMobile { get; set; } = string.Empty;

        [JsonPropertyName("PayerVA")]
        public string PayerVA { get; set; } = string.Empty;

        [JsonPropertyName("PayerAmount")]
        public string PayerAmount { get; set; } = string.Empty;

        [JsonPropertyName("TxnStatus")]
        public string TxnStatus { get; set; } = string.Empty;

        [JsonPropertyName("TxnInitDate")]
        public string TxnInitDate { get; set; } = string.Empty;

        [JsonPropertyName("TxnCompletionDate")]
        public string TxnCompletionDate { get; set; } = string.Empty;
    }
}
