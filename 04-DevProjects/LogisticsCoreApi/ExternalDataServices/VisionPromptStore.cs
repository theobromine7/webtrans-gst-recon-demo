using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

namespace LogisticsCoreApi.ExternalDataServices
{
    /// <summary>
    /// Runtime-editable store for the AI document-reader prompts. Every piece of prompt
    /// text the vision model sees lives in ONE file - <c>vision-prompts.json</c> - sitting
    /// beside appsettings.json (the content root). Edit that file to tune the model's
    /// behaviour; changes are picked up on the next scan, with NO rebuild and NO restart
    /// (the file's last-write time is checked and the prompts reloaded when it changes).
    ///
    /// The file self-seeds from the built-in defaults the first time a scan runs, so there
    /// is a single source of truth in code and the editable copy always matches the shipped
    /// behaviour until someone changes it. If the file is missing, unreadable, invalid, or
    /// only partially filled, the built-in defaults fill the gaps - a bad edit can never
    /// break extraction, only the wording changes.
    ///
    /// Field KEYS and structure stay in <see cref="CnScanSchema"/> (code), because the
    /// parser and the CN mapping depend on them; the file only tunes each field's
    /// human-language DESCRIPTION (under "fieldPrompts", keyed by that fixed key) plus the
    /// surrounding instruction text.
    /// </summary>
    public sealed class VisionPromptsDoc
    {
        [JsonProperty("systemPrompt")]     public string SystemPrompt { get; set; }
        [JsonProperty("userIntroNormal")]  public string UserIntroNormal { get; set; }
        [JsonProperty("userIntroGapFill")] public string UserIntroGapFill { get; set; }
        [JsonProperty("headHeader")]       public string HeadHeader { get; set; }
        [JsonProperty("itemHeader")]       public string ItemHeader { get; set; }
        [JsonProperty("responseFormat")]   public string ResponseFormat { get; set; }
        [JsonProperty("fieldPrompts")]     public Dictionary<string, string> FieldPrompts { get; set; }

        /// <summary>The tuned description for a field, or the code default when not overridden.</summary>
        public string FieldPrompt(string sKey, string sFallback)
        {
            if (FieldPrompts != null && sKey != null
                && FieldPrompts.TryGetValue(sKey, out string sValue) && !string.IsNullOrWhiteSpace(sValue))
            {
                return sValue;
            }
            return sFallback;
        }
    }

    public static class VisionPromptStore
    {
        private const string FileName = "vision-prompts.json";
        private static readonly object _oLock = new object();
        private static VisionPromptsDoc _oCache;
        private static DateTime _dLoadedWriteUtc = DateTime.MinValue;
        private static string _sPath;

        private static string PathToFile()
        {
            if (_sPath != null) { return _sPath; }
            _sPath = Path.Combine(ResolveDir(), FileName);
            return _sPath;
        }

        /// <summary>
        /// The directory the prompt file lives in: the one that holds appsettings.json (the
        /// content root), so it sits beside it in both `dotnet run` (the project folder) and a
        /// published build (the deploy folder). An existing prompt file wins - so the committed
        /// source copy beside appsettings.json is preferred over the build-output copy - and
        /// otherwise the appsettings.json folder is chosen (and seeded there on first use).
        /// </summary>
        private static string ResolveDir()
        {
            List<string> aCandidates = CandidateDirs();
            foreach (string sDir in aCandidates)
            {
                if (File.Exists(Path.Combine(sDir, FileName))) { return sDir; }
            }
            foreach (string sDir in aCandidates)
            {
                if (File.Exists(Path.Combine(sDir, "appsettings.json"))) { return sDir; }
            }
            return Directory.GetCurrentDirectory();
        }

        private static List<string> CandidateDirs()
        {
            List<string> aDirs = new List<string>();
            void Add(string sDir)
            {
                if (!string.IsNullOrWhiteSpace(sDir) && !aDirs.Contains(sDir)) { aDirs.Add(sDir); }
            }
            Add(Directory.GetCurrentDirectory());
            Add(AppContext.BaseDirectory);
            // Dev run: walk up from bin/<cfg>/<tfm> to the project folder that holds appsettings.json.
            string sWalk = AppContext.BaseDirectory;
            for (int i = 0; i < 6 && !string.IsNullOrWhiteSpace(sWalk); i++)
            {
                DirectoryInfo oParent = Directory.GetParent(sWalk);
                if (oParent == null) { break; }
                Add(oParent.FullName);
                sWalk = oParent.FullName;
            }
            return aDirs;
        }

        /// <summary>The active prompts, reloaded from the file whenever it has changed on disk.</summary>
        public static VisionPromptsDoc Current()
        {
            try
            {
                string sPath = PathToFile();
                lock (_oLock)
                {
                    if (!File.Exists(sPath)) { TrySeed(sPath); }
                    DateTime dWriteUtc = File.Exists(sPath) ? File.GetLastWriteTimeUtc(sPath) : DateTime.MinValue;
                    if (_oCache == null || dWriteUtc != _dLoadedWriteUtc)
                    {
                        _oCache = Merge(Defaults(), TryLoad(sPath));
                        _dLoadedWriteUtc = dWriteUtc;
                    }
                    return _oCache;
                }
            }
            catch
            {
                return Defaults();
            }
        }

        private static VisionPromptsDoc TryLoad(string sPath)
        {
            try
            {
                if (!File.Exists(sPath)) { return null; }
                return JsonConvert.DeserializeObject<VisionPromptsDoc>(File.ReadAllText(sPath));
            }
            catch
            {
                return null;
            }
        }

        private static void TrySeed(string sPath)
        {
            try
            {
                File.WriteAllText(sPath, SeedJson(Defaults()));
            }
            catch
            {
                // Read-only deployment: in-memory defaults still serve; nothing to seed.
            }
        }

        private static string SeedJson(VisionPromptsDoc d)
        {
            JObject o = new JObject
            {
                ["_help"] = "Tune the AI document reader here. Edits apply at runtime - NO API rebuild or restart "
                          + "needed (the next scan reloads this file). Field keys are fixed in code; change each "
                          + "field's description under \"fieldPrompts\" and the instruction text below. Any value "
                          + "left blank or removed falls back to the built-in default. Delete this file to "
                          + "regenerate the defaults.",
                ["systemPrompt"]     = d.SystemPrompt,
                ["userIntroNormal"]  = d.UserIntroNormal,
                ["userIntroGapFill"] = d.UserIntroGapFill,
                ["headHeader"]       = d.HeadHeader,
                ["itemHeader"]       = d.ItemHeader,
                ["responseFormat"]   = d.ResponseFormat,
                ["fieldPrompts"]     = JObject.FromObject(d.FieldPrompts),
            };
            return o.ToString(Formatting.Indented);
        }

        private static VisionPromptsDoc Merge(VisionPromptsDoc oBase, VisionPromptsDoc oOver)
        {
            if (oOver == null) { return oBase; }
            VisionPromptsDoc oResult = new VisionPromptsDoc
            {
                SystemPrompt     = Pick(oOver.SystemPrompt,     oBase.SystemPrompt),
                UserIntroNormal  = Pick(oOver.UserIntroNormal,  oBase.UserIntroNormal),
                UserIntroGapFill = Pick(oOver.UserIntroGapFill, oBase.UserIntroGapFill),
                HeadHeader       = Pick(oOver.HeadHeader,       oBase.HeadHeader),
                ItemHeader       = Pick(oOver.ItemHeader,       oBase.ItemHeader),
                ResponseFormat   = Pick(oOver.ResponseFormat,   oBase.ResponseFormat),
                FieldPrompts     = new Dictionary<string, string>(oBase.FieldPrompts),
            };
            if (oOver.FieldPrompts != null)
            {
                foreach (KeyValuePair<string, string> kv in oOver.FieldPrompts)
                {
                    if (!string.IsNullOrWhiteSpace(kv.Value)) { oResult.FieldPrompts[kv.Key] = kv.Value; }
                }
            }
            return oResult;
        }

        private static string Pick(string sPreferred, string sFallback)
            => string.IsNullOrWhiteSpace(sPreferred) ? sFallback : sPreferred;

        /// <summary>The built-in prompts - the single source of truth the file seeds from.</summary>
        public static VisionPromptsDoc Defaults()
        {
            return new VisionPromptsDoc
            {
                SystemPrompt =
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
                    "- Dates on these Indian documents are written DAY first (DD/MM/YYYY, DD-MM-YY, DD.MM.YYYY): 02/10/2026 is 2 October 2026, never 10 February. Normalize dates to YYYY-MM-DD. Preserve GSTINs exactly as written (letters upper-case).\n" +
                    "- Amounts and weights must be plain numbers (no currency symbols, units or thousands separators).",
                UserIntroNormal = "Extract the following fields from the document image.",
                UserIntroGapFill =
                    "An authoritative e-way bill lookup already supplied the parties, route, goods " +
                    "description, quantities and invoice details for this shipment. Do NOT return those. " +
                    "Return ONLY the remaining fields below, read from the document image.",
                HeadHeader = "Head fields (one object named \"head\"):",
                ItemHeader = "Item fields (an array named \"items\", one object per goods line):",
                ResponseFormat =
                    "Respond with exactly: {\"head\": { <field>: {\"value\":...,\"confidence\":...}, ... }, " +
                    "\"items\": [ { <field>: {\"value\":...,\"confidence\":...}, ... } ] }.\n" +
                    "If there are no goods lines, return \"items\": [].\n" +
                    // Minified output: ~38% fewer output tokens (faster) with no accuracy loss in testing.
                    "Output minified JSON on one line (no spaces or line breaks); confidence with at most 2 decimals.",
                FieldPrompts = CnScanSchema.Fields.ToDictionary(f => f.Key, f => f.Prompt),
            };
        }
    }
}
