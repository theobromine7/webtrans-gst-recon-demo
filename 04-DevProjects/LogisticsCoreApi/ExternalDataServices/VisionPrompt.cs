using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Newtonsoft.Json.Linq;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// The shared, provider-neutral half of document extraction: the exact prompt every
    /// provider sends and the parser that turns the model's JSON text into a VisionResult.
    /// Keeping this in one place means Claude, an OpenAI-compatible model and Ollama all
    /// ask for - and return - identical fields; a provider class only owns the HTTP wire
    /// format and how to pull the assistant's text out of its own response envelope.
    /// </summary>
    public static class VisionPrompt
    {
        // The prompt TEXT now lives in the runtime-editable vision-prompts.json (see
        // VisionPromptStore) so it can be tuned without rebuilding the API. The field KEYS
        // and structure stay in CnScanSchema (code), because the parser and CN mapping
        // depend on them; only each field's description and the surrounding wording are
        // read from the file, with the built-in defaults filling any gap.
        public static string BuildSystemPrompt()
        {
            return VisionPromptStore.Current().SystemPrompt;
        }

        public static string BuildUserPrompt(bool lGapFill)
        {
            VisionPromptsDoc oDoc = VisionPromptStore.Current();
            StringBuilder oPrompt = new StringBuilder();

            oPrompt.AppendLine(lGapFill ? oDoc.UserIntroGapFill : oDoc.UserIntroNormal);

            oPrompt.AppendLine();
            oPrompt.AppendLine(oDoc.HeadHeader);
            foreach (CnScanField oField in CnScanSchema.ForScope(CnScanSchema.Head, lGapFill))
            {
                oPrompt.AppendLine("  - " + oField.Key + ": " + oDoc.FieldPrompt(oField.Key, oField.Prompt));
            }

            oPrompt.AppendLine();
            oPrompt.AppendLine(oDoc.ItemHeader);
            foreach (CnScanField oField in CnScanSchema.ForScope(CnScanSchema.Item, lGapFill))
            {
                oPrompt.AppendLine("  - " + oField.Key + ": " + oDoc.FieldPrompt(oField.Key, oField.Prompt));
            }

            oPrompt.AppendLine();
            oPrompt.AppendLine(oDoc.ResponseFormat);

            return oPrompt.ToString();
        }

        /// <summary>Splits a data: URL into media type + base64, or defaults to image/jpeg for raw base64.</summary>
        public static (string MediaType, string Data) SplitImage(string sImageBase64)
        {
            string sValue = (sImageBase64 ?? "").Trim();
            if (sValue.StartsWith("data:", StringComparison.OrdinalIgnoreCase))
            {
                int nComma = sValue.IndexOf(',');
                if (nComma > 0)
                {
                    string sHeader = sValue.Substring(5, nComma - 5); // e.g. image/png;base64
                    string sMediaType = sHeader.Split(';')[0];
                    if (string.IsNullOrWhiteSpace(sMediaType)) { sMediaType = "image/jpeg"; }
                    return (sMediaType, sValue.Substring(nComma + 1));
                }
            }
            return ("image/jpeg", sValue);
        }

        /// <summary>A data: URL built from raw/base64 image data, for OpenAI-style image_url content.</summary>
        public static string ToDataUrl(string sImageBase64)
        {
            string sValue = (sImageBase64 ?? "").Trim();
            if (sValue.StartsWith("data:", StringComparison.OrdinalIgnoreCase)) { return sValue; }
            (string sMediaType, string sData) = SplitImage(sValue);
            return "data:" + sMediaType + ";base64," + sData;
        }

        /// <summary>
        /// Turns a model's reply text into a VisionResult. Responses may carry prose or a
        /// markdown fence around the JSON even though strict JSON is requested, so the first
        /// balanced { ... } object is extracted before parsing.
        /// </summary>
        public static VisionResult ParseModelText(string sModelText)
        {
            string sPayload = extractJsonObject(sModelText ?? "");
            if (string.IsNullOrWhiteSpace(sPayload))
            {
                throw new InvalidOperationException("The document reader returned no readable result.");
            }

            JObject oExtract = JObject.Parse(sPayload);
            VisionResult oResult = new VisionResult();

            if (oExtract["head"] is JObject oHead)
            {
                readFields(oHead, oResult.Head);
            }

            if (oExtract["items"] is JArray aItems)
            {
                foreach (JToken oItemToken in aItems)
                {
                    if (oItemToken is JObject oItem)
                    {
                        Dictionary<string, VisionField> oRow = new Dictionary<string, VisionField>();
                        readFields(oItem, oRow);
                        if (oRow.Values.Any(f => !string.IsNullOrWhiteSpace(f.Value)))
                        {
                            oResult.Items.Add(oRow);
                        }
                    }
                }
            }

            return oResult;
        }

        private static void readFields(JObject oSource, Dictionary<string, VisionField> oTarget)
        {
            foreach (var oProperty in oSource.Properties())
            {
                JToken oValueToken = oProperty.Value;
                string? sValue;
                double nConfidence;

                if (oValueToken is JObject oFieldObj)
                {
                    JToken? oInner = oFieldObj["value"];
                    sValue = (oInner == null || oInner.Type == JTokenType.Null) ? null : oInner.ToString();
                    nConfidence = oFieldObj["confidence"]?.Type == JTokenType.Float || oFieldObj["confidence"]?.Type == JTokenType.Integer
                        ? oFieldObj["confidence"]!.Value<double>()
                        : 0.0;
                }
                else
                {
                    // Tolerate a bare value (no {value,confidence} wrapper).
                    sValue = oValueToken.Type == JTokenType.Null ? null : oValueToken.ToString();
                    nConfidence = 0.0;
                }

                if (string.IsNullOrWhiteSpace(sValue)) { continue; }
                oTarget[oProperty.Name] = new VisionField { Value = sValue.Trim(), Confidence = nConfidence };
            }
        }

        /// <summary>
        /// Returns the first balanced top-level { ... } object in the text. If the model's
        /// reply ends with brackets still open (it occasionally drops the final "}" or "]}")
        /// the missing closers are appended in the right order; the caller still parses the
        /// result strictly, so a reply that is genuinely cut off mid-value is still rejected.
        /// </summary>
        private static string extractJsonObject(string sText)
        {
            if (string.IsNullOrEmpty(sText)) { return ""; }
            int nStart = sText.IndexOf('{');
            if (nStart < 0) { return ""; }

            Stack<char> aOpen = new Stack<char>();
            bool lInString = false;
            bool lEscaped = false;
            for (int i = nStart; i < sText.Length; i++)
            {
                char c = sText[i];
                if (lInString)
                {
                    if (lEscaped) { lEscaped = false; }
                    else if (c == '\\') { lEscaped = true; }
                    else if (c == '"') { lInString = false; }
                    continue;
                }
                if (c == '"') { lInString = true; }
                else if (c == '{' || c == '[') { aOpen.Push(c); }
                else if (c == '}' || c == ']')
                {
                    if (aOpen.Count > 0) { aOpen.Pop(); }
                    if (aOpen.Count == 0) { return sText.Substring(nStart, i - nStart + 1); }
                }
            }

            if (lInString || aOpen.Count == 0) { return ""; }
            // Unclosed at the end of the reply: close what is still open, innermost first.
            string sBody = sText.Substring(nStart).TrimEnd().TrimEnd('`').TrimEnd();
            // Ending on "," or ":" means the reply was cut off mid-object, not merely missing
            // its closers - reject rather than accept a silently partial result.
            if (sBody.EndsWith(",") || sBody.EndsWith(":")) { return ""; }
            StringBuilder oRepaired = new StringBuilder(sBody);
            while (aOpen.Count > 0) { oRepaired.Append(aOpen.Pop() == '{' ? '}' : ']'); }
            return oRepaired.ToString();
        }
    }
}
