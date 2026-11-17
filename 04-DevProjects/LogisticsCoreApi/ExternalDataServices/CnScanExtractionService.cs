using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Backend for the dashboard AI Scan-to-Create CN flow. Takes a document image
    /// (and the EWB number the phone decoded on-device, if any) and returns a
    /// pre-filled CN the operator reviews and confirms - it never saves anything.
    ///
    /// Two branches (see the pasted spec):
    ///   EWB present -> the structured E-Way Bill lookup is the SOURCE OF TRUTH;
    ///                  Claude runs in gap-fill mode for only the hand-entered extras
    ///                  (weights, vehicle, date). On any overlap the EWB value wins.
    ///   No EWB      -> Claude extracts every CN field, and the parties it reads are
    ///                  matched against the master through the same resolver SP the
    ///                  EWB path uses (match-only: nothing is created here).
    ///
    /// GSTINs are format+checksum validated before they are trusted. Low-confidence
    /// fields are flagged so the confirmation screen can highlight them.
    /// </summary>
    public static class CnScanExtractionService
    {
        private const double LowConfidenceThreshold = 0.60;

        public static ApiOutputWrap Extract(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap { DataOutPackets = new Dictionary<string, string>() };
            List<string> aWarnings = new List<string>();

            try
            {
                string sImageBase64 = readPacket(oPostData, "ImageBase64");
                string sEwbNumber = firstTwelveDigits(readPacket(oPostData, "EwbNumber"));
                string sModeHint = readPacket(oPostData, "Mode");

                if (string.IsNullOrWhiteSpace(sImageBase64))
                {
                    return fail(oApiOutput, "No document image was received.");
                }

                IConfiguration? oConfiguration = oHttpContext?.RequestServices?.GetService<IConfiguration>();
                // Provider (Claude / OpenAI-compatible / Ollama) is chosen from config; see
                // VisionProviderFactory. Nothing below this line knows which model is used.
                IVisionProvider oProvider = VisionProviderFactory.Create(oConfiguration);
                if (!oProvider.IsConfigured())
                {
                    return fail(oApiOutput, "The AI document reader is not configured on this server (set Vision:Provider and that provider's key/url).");
                }

                // The EWB number drives the mode; an explicit "full" hint can force a full read.
                bool lHasEwb = sEwbNumber.Length == 12 && !string.Equals(sModeHint, "full", StringComparison.OrdinalIgnoreCase);

                JObject oResponse = new JObject();
                JObject oHead = new JObject();
                JArray aItems = new JArray();
                JObject oParties = new JObject();
                bool lEwbUsed = false;

                if (lHasEwb)
                {
                    lEwbUsed = buildFromEwayBill(oPostData, oHttpContext, oConfiguration!, sEwbNumber,
                        oHead, aItems, oParties, aWarnings);
                }

                if (!lEwbUsed)
                {
                    buildFromAiOnly(oPostData, oProvider, sImageBase64, oHead, aItems, oParties, aWarnings);
                }
                else
                {
                    // EWB was authoritative; the model gap-fills only the extras it does not carry.
                    gapFillWithAi(oProvider, sImageBase64, oHead, aItems, aWarnings);
                }

                oResponse["ewbUsed"] = lEwbUsed;
                oResponse["head"] = oHead;
                oResponse["items"] = aItems;
                oResponse["parties"] = oParties;
                oResponse["warnings"] = JArray.FromObject(aWarnings);

                oApiOutput.Result = 1;
                oApiOutput.DataOutPackets["CnScan"] = oResponse.ToString(Formatting.None);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.Extract()", oException);
                return fail(oApiOutput, "Could not read the document. " + oException.Message);
            }

            return oApiOutput;
        }

        // ---- EWB branch (source of truth) -------------------------------------

        private static bool buildFromEwayBill(
            ApiInputWrap oPostData, HttpContext oHttpContext, IConfiguration oConfiguration, string sEwbNumber,
            JObject oHead, JArray aItems, JObject oParties, List<string> aWarnings)
        {
            // Reuse the exact E-Way Bill lookup the manual CN screen uses - same
            // provider call, same party resolution - rather than a second path.
            oPostData.DataInPackets ??= new Dictionary<string, string>();
            oPostData.DataInPackets["EwayBillNo"] = sEwbNumber;
            oPostData.DataInPackets["Target"] = "head";
            oPostData.DataInPackets["Gstin"] = "";

            ApiOutputWrap oEwb = EwayBillLookup.Get_EwayBillData(oPostData, oHttpContext);
            if (oEwb.Result < 0 || oEwb.DataOutPackets == null || !oEwb.DataOutPackets.ContainsKey("EwayBillHead"))
            {
                // Fall back to a full AI read; the number still pre-fills so the operator can retry.
                aWarnings.Add("E-Way Bill " + sEwbNumber + " could not be fetched; reading the whole document instead. "
                    + (oEwb.ErrorMsg ?? ""));
                return false;
            }

            JObject oEwbHead = JObject.Parse(oEwb.DataOutPackets["EwayBillHead"]);
            JArray oEwbItems = oEwb.DataOutPackets.ContainsKey("EwayBillItems")
                ? JArray.Parse(oEwb.DataOutPackets["EwayBillItems"]) : new JArray();

            putRef(oHead, "Consignor", str(oEwbHead, "ConsignorCode"), str(oEwbHead, "ConsignorText"), 1.0, "ewb");
            putRef(oHead, "CollectionArea", str(oEwbHead, "CollectionAreaCode"), str(oEwbHead, "CollectionAreaText"), 1.0, "ewb");
            putRef(oHead, "Consignee", str(oEwbHead, "ConsigneeCode"), str(oEwbHead, "ConsigneeText"), 1.0, "ewb");
            putRef(oHead, "DeliveryArea", str(oEwbHead, "DeliveryAreaCode"), str(oEwbHead, "DeliveryAreaText"), 1.0, "ewb");
            putText(oHead, "EwayBillNumber", firstNonEmpty(str(oEwbHead, "EwayBillNo"), sEwbNumber), 1.0, "ewb");

            addParty(oParties, "consignor", str(oEwbHead, "ConsignorCode"), str(oEwbHead, "ConsignorText"),
                str(oEwbHead, "ConsignorGstNo"), boolOf(oEwbHead, "ConsignorIsNew"), aWarnings);
            addParty(oParties, "consignee", str(oEwbHead, "ConsigneeCode"), str(oEwbHead, "ConsigneeText"),
                str(oEwbHead, "ConsigneeGstNo"), boolOf(oEwbHead, "ConsigneeIsNew"), aWarnings);

            foreach (JToken oItemToken in oEwbItems)
            {
                JObject oEwbItem = (JObject)oItemToken;
                JObject oItem = new JObject();
                putText(oItem, "PartNo", firstNonEmpty(str(oEwbItem, "PartNo"), str(oEwbItem, "ProductName")), 1.0, "ewb");
                putText(oItem, "ItemDescription", str(oEwbItem, "ItemDescription"), 1.0, "ewb");
                putText(oItem, "ItemQty", str(oEwbItem, "ItemQty"), 1.0, "ewb");
                putText(oItem, "InvoiceNo", str(oEwbItem, "InvoiceNo"), 1.0, "ewb");
                putText(oItem, "InvoiceAmount", str(oEwbItem, "InvoiceAmount"), 1.0, "ewb");
                aItems.Add(oItem);
            }

            return true;
        }

        private static void gapFillWithAi(
            IVisionProvider oProvider, string sImageBase64,
            JObject oHead, JArray aItems, List<string> aWarnings)
        {
            VisionResult oAi = runVision(oProvider, sImageBase64, true, aWarnings);
            if (oAi == null) { return; }

            // Head extras the EWB API does not return. EWB-provided fields are already
            // on oHead; only fill what is still missing (EWB wins on any overlap).
            mergeAiHead(oHead, oAi.Head, fillOnlyMissing: true);

            // Merge Claude weights into the EWB item lines by position.
            for (int i = 0; i < aItems.Count && i < oAi.Items.Count; i++)
            {
                JObject oItem = (JObject)aItems[i];
                mergeAiItem(oItem, oAi.Items[i], fillOnlyMissing: true);
            }
            // Any extra AI lines beyond the EWB bill are appended (nothing dropped).
            for (int i = aItems.Count; i < oAi.Items.Count; i++)
            {
                JObject oItem = new JObject();
                mergeAiItem(oItem, oAi.Items[i], fillOnlyMissing: false);
                if (oItem.HasValues) { aItems.Add(oItem); }
            }
        }

        // ---- No-EWB branch (full AI read) -------------------------------------

        private static void buildFromAiOnly(
            ApiInputWrap oPostData, IVisionProvider oProvider, string sImageBase64,
            JObject oHead, JArray aItems, JObject oParties, List<string> aWarnings)
        {
            VisionResult oAi = runVision(oProvider, sImageBase64, false, aWarnings);
            if (oAi == null) { return; }

            mergeAiHead(oHead, oAi.Head, fillOnlyMissing: false);
            foreach (Dictionary<string, VisionField> oRow in oAi.Items)
            {
                JObject oItem = new JObject();
                mergeAiItem(oItem, oRow, fillOnlyMissing: false);
                if (oItem.HasValues) { aItems.Add(oItem); }
            }

            // Match the parties Claude read against the master (match-only: create nothing).
            resolveAiParties(oPostData, oAi, oHead, oParties, aWarnings);
        }

        /// <summary>
        /// Builds the resolver payload (same shape the EWB path serializes) from the
        /// AI-read parties and runs lgt_sp_ResolveEwayBillEntities match-only, so an
        /// unmatched consignor/consignee is flagged "needs creation" rather than
        /// created. Fills the resolved Code/Text onto the head when matched.
        /// </summary>
        private static void resolveAiParties(
            ApiInputWrap oPostData, VisionResult oAi, JObject oHead, JObject oParties, List<string> aWarnings)
        {
            string sConsignorGst = aiValue(oAi.Head, "ConsignorGstNo");
            string sConsigneeGst = aiValue(oAi.Head, "ConsigneeGstNo");
            validateGstin("consignor", sConsignorGst, aWarnings);
            validateGstin("consignee", sConsigneeGst, aWarnings);

            var oPayload = new
            {
                // The resolver SP hard-rejects an empty EwayBillNo (it is built for the
                // EWB flow), yet it matches parties purely on GSTIN/name and, in match-only
                // mode (lCreateMissingParties=false), never persists this value. So the AI
                // path passes a clearly-synthetic marker just to clear that guard.
                EwayBillNo = "AI-SCAN",
                DocNo = aiFirstItemValue(oAi, "InvoiceNo"),
                DocDate = aiValue(oAi.Head, "LrDate"),
                FromGstin = sConsignorGst,
                FromTrdName = aiValue(oAi.Head, "ConsignorName"),
                FromAddr1 = aiValue(oAi.Head, "ConsignorAddress"),
                FromPlace = aiValue(oAi.Head, "FromLocation"),
                ToGstin = sConsigneeGst,
                ToTrdName = aiValue(oAi.Head, "ConsigneeName"),
                ToAddr1 = aiValue(oAi.Head, "ConsigneeAddress"),
                ToPlace = aiValue(oAi.Head, "ToLocation"),
                VehicleNo = aiValue(oAi.Head, "VehicleNo"),
                ItemList = oAi.Items.Select((oRow, nIndex) => new
                {
                    ItemNo = nIndex + 1,
                    ProductName = aiValue(oRow, "PartNo"),
                    ProductDesc = aiValue(oRow, "ItemDescription"),
                    Quantity = aiValue(oRow, "ItemQty"),
                    TaxableAmount = aiValue(oRow, "InvoiceAmount"),
                }).ToList(),
            };

            int nBusAccRowId = toInt(oPostData.LogisticSessionData?.LoginAccount?.Code);
            int nLoginBranchRowId = toInt(oPostData.LogisticSessionData?.LoginBranch?.Code);
            if (nBusAccRowId <= 0)
            {
                aWarnings.Add("Could not match parties to the master (no business account on the session).");
                addParty(oParties, "consignor", "", oPayload.FromTrdName, sConsignorGst, false, aWarnings);
                addParty(oParties, "consignee", "", oPayload.ToTrdName, sConsigneeGst, false, aWarnings);
                return;
            }

            Dictionary<string, object?> oResolvedHead = new Dictionary<string, object?>();
            List<Dictionary<string, object?>> aResolvedItems = new List<Dictionary<string, object?>>();
            try
            {
                EwayBillLookup.ResolveEntities(JsonConvert.SerializeObject(oPayload),
                    nBusAccRowId, nLoginBranchRowId, false, oResolvedHead, aResolvedItems);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.resolveAiParties()", oException);
                aWarnings.Add("Could not match parties to the master.");
            }

            string sConsignorCode = dictStr(oResolvedHead, "ConsignorCode");
            string sConsigneeCode = dictStr(oResolvedHead, "ConsigneeCode");

            if (isResolved(sConsignorCode))
            {
                putRef(oHead, "Consignor", sConsignorCode, dictStr(oResolvedHead, "ConsignorText"), 1.0, "match");
                putRef(oHead, "CollectionArea", dictStr(oResolvedHead, "CollectionAreaCode"),
                    dictStr(oResolvedHead, "CollectionAreaText"), 1.0, "match");
            }
            if (isResolved(sConsigneeCode))
            {
                putRef(oHead, "Consignee", sConsigneeCode, dictStr(oResolvedHead, "ConsigneeText"), 1.0, "match");
                putRef(oHead, "DeliveryArea", dictStr(oResolvedHead, "DeliveryAreaCode"),
                    dictStr(oResolvedHead, "DeliveryAreaText"), 1.0, "match");
            }

            addParty(oParties, "consignor", sConsignorCode,
                firstNonEmpty(dictStr(oResolvedHead, "ConsignorText"), oPayload.FromTrdName), sConsignorGst, false, aWarnings);
            addParty(oParties, "consignee", sConsigneeCode,
                firstNonEmpty(dictStr(oResolvedHead, "ConsigneeText"), oPayload.ToTrdName), sConsigneeGst, false, aWarnings);
        }

        // ---- Claude + merge helpers -------------------------------------------

        private static VisionResult? runVision(
            IVisionProvider oProvider, string sImageBase64, bool lGapFill, List<string> aWarnings)
        {
            try
            {
                return oProvider.ExtractAsync(sImageBase64, lGapFill).GetAwaiter().GetResult();
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("CnScanExtractionService.runVision()", oException);
                aWarnings.Add(oException.Message);
                return null;
            }
        }

        private static readonly HashSet<string> aHeadTextKeys = new HashSet<string>(StringComparer.Ordinal)
        { "VehicleNo", "LrDate", "EwayBillNumber" };

        private static void mergeAiHead(JObject oHead, Dictionary<string, VisionField> oAiHead, bool fillOnlyMissing)
        {
            foreach (var oField in oAiHead)
            {
                // The resolver owns the party/route reference fields; here only the
                // plain head text fields Claude is asked for are written.
                if (!aHeadTextKeys.Contains(oField.Key)) { continue; }
                if (fillOnlyMissing && oHead[oField.Key] != null) { continue; }
                string sAiValue = oField.Value.Value;
                if (oField.Key == "EwayBillNumber")
                {
                    // An e-way bill number is exactly 12 digits. Anything else the model put
                    // here (a GSTIN, an ENRL / enrolment no., a GC no.) is dropped rather than
                    // pre-filled into the CN.
                    sAiValue = System.Text.RegularExpressions.Regex.Replace(sAiValue ?? "", "[\\s-]", "");
                    if (!System.Text.RegularExpressions.Regex.IsMatch(sAiValue, "^\\d{12}$")) { continue; }
                }
                putText(oHead, oField.Key, sAiValue, oField.Value.Confidence, "ai");
            }
        }

        private static readonly string[] aItemKeys =
            { "PartNo", "ItemDescription", "ItemQty", "InvoiceNo", "InvoiceAmount", "ItemActualWeight", "ItemChargedWeight" };

        private static void mergeAiItem(JObject oItem, Dictionary<string, VisionField> oAiItem, bool fillOnlyMissing)
        {
            foreach (string sKey in aItemKeys)
            {
                if (!oAiItem.ContainsKey(sKey)) { continue; }
                if (fillOnlyMissing && oItem[sKey] != null) { continue; }
                putText(oItem, sKey, oAiItem[sKey].Value, oAiItem[sKey].Confidence, "ai");
            }
        }

        // ---- field / party emitters -------------------------------------------

        private static void putText(JObject oTarget, string sKey, string? sValue, double nConfidence, string sSource)
        {
            if (string.IsNullOrWhiteSpace(sValue)) { return; }
            oTarget[sKey] = new JObject
            {
                ["value"] = sValue.Trim(),
                ["confidence"] = nConfidence,
                ["lowConfidence"] = isLow(nConfidence),
                ["source"] = sSource,
            };
        }

        private static void putRef(JObject oTarget, string sKey, string? sCode, string? sText, double nConfidence, string sSource)
        {
            if (!isResolved(sCode) && string.IsNullOrWhiteSpace(sText)) { return; }
            oTarget[sKey] = new JObject
            {
                ["value"] = sText ?? "",
                ["code"] = sCode ?? "",
                ["text"] = sText ?? "",
                ["confidence"] = nConfidence,
                ["lowConfidence"] = isLow(nConfidence),
                ["source"] = sSource,
            };
        }

        private static void addParty(
            JObject oParties, string sRole, string? sCode, string? sText, string? sGstNo, bool lIsNew, List<string> aWarnings)
        {
            bool lMatched = isResolved(sCode);
            bool lGstinValid = !GstinValidator.IsUnregistered(sGstNo) && GstinValidator.IsValid(sGstNo);

            oParties[sRole] = new JObject
            {
                ["code"] = sCode ?? "",
                ["text"] = sText ?? "",
                ["gstNo"] = sGstNo ?? "",
                ["gstinValid"] = GstinValidator.IsUnregistered(sGstNo) ? (JToken)JValue.CreateNull() : lGstinValid,
                ["matched"] = lMatched,
                ["needsCreation"] = !lMatched,
                ["isNew"] = lIsNew,
            };
        }

        private static void validateGstin(string sRole, string? sGstin, List<string> aWarnings)
        {
            if (GstinValidator.IsUnregistered(sGstin)) { return; }
            if (!GstinValidator.IsValid(sGstin))
            {
                aWarnings.Add("The " + sRole + " GSTIN read from the document (" + sGstin
                    + ") is not a valid GSTIN - please check it.");
            }
        }

        // ---- small readers -----------------------------------------------------

        private static bool isLow(double nConfidence) => nConfidence > 0 && nConfidence < LowConfidenceThreshold;

        private static bool isResolved(string? sCode)
        {
            string sValue = (sCode ?? "").Trim();
            return sValue.Length > 0 && sValue != "-1" && sValue != "0";
        }

        private static string aiValue(Dictionary<string, VisionField> oFields, string sKey)
        {
            return oFields.TryGetValue(sKey, out VisionField? oField) ? (oField.Value ?? "") : "";
        }

        private static string aiFirstItemValue(VisionResult oAi, string sKey)
        {
            return oAi.Items.Count > 0 ? aiValue(oAi.Items[0], sKey) : "";
        }

        private static string str(JObject oObject, string sKey)
        {
            JToken? oToken = oObject[sKey];
            return oToken == null || oToken.Type == JTokenType.Null ? "" : oToken.ToString();
        }

        private static bool boolOf(JObject oObject, string sKey)
        {
            JToken? oToken = oObject[sKey];
            if (oToken == null || oToken.Type == JTokenType.Null) { return false; }
            if (oToken.Type == JTokenType.Boolean) { return oToken.Value<bool>(); }
            string sValue = oToken.ToString().Trim().ToLowerInvariant();
            return sValue == "1" || sValue == "true" || sValue == "y" || sValue == "yes";
        }

        private static string dictStr(Dictionary<string, object?> oDict, string sKey)
        {
            return oDict.TryGetValue(sKey, out object? oValue) && oValue != null
                ? Convert.ToString(oValue, System.Globalization.CultureInfo.InvariantCulture) ?? "" : "";
        }

        private static string firstTwelveDigits(string sRaw)
        {
            if (string.IsNullOrEmpty(sRaw)) { return ""; }
            var oMatch = System.Text.RegularExpressions.Regex.Match(sRaw, "\\d{12}");
            return oMatch.Success ? oMatch.Value : "";
        }

        private static string firstNonEmpty(params string?[] aValues)
        {
            foreach (string? sValue in aValues)
            {
                if (!string.IsNullOrWhiteSpace(sValue)) { return sValue!.Trim(); }
            }
            return "";
        }

        private static string readPacket(ApiInputWrap oPostData, string sKey)
        {
            if (oPostData.DataInPackets != null && oPostData.DataInPackets.ContainsKey(sKey))
            {
                return oPostData.DataInPackets[sKey] ?? "";
            }
            return "";
        }

        private static int toInt(string? sValue) => int.TryParse(sValue, out int nValue) ? nValue : 0;

        private static ApiOutputWrap fail(ApiOutputWrap oApiOutput, string sMessage)
        {
            oApiOutput.Result = -1;
            oApiOutput.ErrorMsg = sMessage;
            oApiOutput.DataOutPackets ??= new Dictionary<string, string>();
            oApiOutput.DataOutPackets["StatusMsg"] = sMessage;
            return oApiOutput;
        }
    }
}
