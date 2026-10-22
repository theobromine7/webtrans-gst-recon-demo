namespace LogisticsCoreApi.ExternalDataModel
{
    public class ICICICCallbackRequest
    {
        public string requestId { get; set; } = string.Empty;
        public string service { get; set; } = string.Empty;
        public string encryptedKey { get; set; } = string.Empty;
        public string oaepHashingAlgorithm { get; set; } = string.Empty;
        public string iv { get; set; } = string.Empty;
        public string encryptedData { get; set; } = string.Empty;
        public string clientInfo { get; set; } = string.Empty;
        public string optionalParam { get; set; } = string.Empty;
    }
}
