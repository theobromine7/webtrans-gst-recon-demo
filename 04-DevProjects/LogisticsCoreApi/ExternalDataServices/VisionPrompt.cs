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
        public static string BuildSystemPrompt()
        {
            return
                "You are extracting fields to create a consignment note (CN / LR) for an Indian logistics " +
                "system. The attached image is a shipping document that may be HANDWRITTEN or PRINTED - an " +
                "invoice or an e-way bill. Read carefully; handwriting may be messy.\n\n" +
                "Rules:\n" +
                "- Return STRICT JSON only, no prose and no markdown, matching the schema the user describes.\n" +
                "- For every field return an object { \"value\": <string or null>, \"confidence\": <0.0-1.0> }.\n" +
                "- Use null for the value and a low confidence when a field is not present on the document.\n" +
                "- Set confidence low when handwriting is ambiguous or the value is inferred rather than read.\n" +
                "- Do NOT guess GSTINs or numbers you cannot clearly read - return null with low confidence " +
                "rather than a plausible-looking fabrication.\n" +
                "- Normalize dates to YYYY-MM-DD. Preserve GSTINs exactly as written (letters upper-case).\n" +
                "- Amounts and weights must be plain numbers (no currency symbols, units or thousands separators).";
        }

        public static string BuildUserPrompt(bool lGapFill)
        {
            StringBuilder oPrompt = new StringBuilder();

            if (lGapFill)
            {
                oPrompt.AppendLine(
                    "An authoritative e-way bill lookup already supplied the parties, route, goods " +
                    "description, quantities and invoice details for this shipment. Do NOT return those. " +
                    "Return ONLY the remaining fields below, read from the document image.");
            }
            else
            {
                oPrompt.AppendLine("Extract the following fields from the document image.");
            }

            oPrompt.AppendLine();
            oPrompt.AppendLine("Head fields (one object named \"head\"):");
            foreach (CnScanField oField in CnScanSchema.ForScope(CnScanSchema.Head, lGapFill))
            {
                oPrompt.AppendLine("  - " + oField.Key + ": " + oField.Prompt);
            }

            oPrompt.AppendLine();
            oPrompt.AppendLine("Item fields (an array named \"items\", one object per goods line):");
            foreach (CnScanField oField in CnScanSchema.ForScope(CnScanSchema.Item, lGapFill))
            {
                oPrompt.AppendLine("  - " + oField.Key + ": " + oField.Prompt);
            }

            oPrompt.AppendLine();
            oPrompt.AppendLine(
                "Respond with exactly: {\"head\": { <field>: {\"value\":...,\"confidence\":...}, ... }, " +
                "\"items\": [ { <field>: {\"value\":...,\"confidence\":...}, ... } ] }.");
            oPrompt.AppendLine("If there are no goods lines, return \"items\": [].");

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

        /// <summary>Returns the first balanced top-level { ... } object in the text.</summary>
        private static string extractJsonObject(string sText)
        {
            if (string.IsNullOrEmpty(sText)) { return ""; }
            int nStart = sText.IndexOf('{');
            if (nStart < 0) { return ""; }

            int nDepth = 0;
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
                else if (c == '{') { nDepth++; }
                else if (c == '}')
                {
                    nDepth--;
                    if (nDepth == 0) { return sText.Substring(nStart, i - nStart + 1); }
                }
            }
            return "";
        }
    }
}
