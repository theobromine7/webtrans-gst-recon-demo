using System;
using System.Collections.Generic;
using System.Linq;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using LogisticsCoreApi.DataServices.Tools;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Ai
{
    /// <summary>
    /// Curated, READ-ONLY tools the chat model may call (Option A). Each tool maps to a vetted
    /// stored procedure run through ToolsDataAccess.ExecuteProcedure, which the rest of the app
    /// already uses and which scopes queries to the caller's login branch/user. The model can
    /// ONLY call tools defined here — it never writes SQL and never writes data.
    ///
    /// Add a tool: (1) add its schema to Definitions(), (2) add a case to Execute() that builds
    /// the SP params from the tool args + scope and calls runSp(). Keep SPs read-only.
    /// </summary>
    public static class AiTools
    {
        private const int MaxResultChars = 6000; // keep tool results from blowing the context window

        /// <summary>Anthropic tool definitions (name, description, input_schema).</summary>
        public static JArray Definitions()
        {
            return new JArray
            {
                new JObject
                {
                    ["name"] = "get_operations_summary",
                    ["description"] = "Operations summary for the user's branch: counts of bookings/consignments, deliveries, and pending work over a time range. Use for questions like 'what's pending', 'how many bookings today', 'show my branch activity'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["range"] = new JObject
                            {
                                ["type"] = "string",
                                ["enum"] = new JArray("TODAY", "7_DAYS", "MONTH"),
                                ["description"] = "Time window. Default 7_DAYS.",
                            },
                        },
                        ["required"] = new JArray(),
                    },
                },
                new JObject
                {
                    ["name"] = "search_consignments",
                    ["description"] = "Search/look up consignments (CN / LR / GC) for the user's branch by CN number (partial allowed) and status. Use for 'status of CN 12345', 'find consignment', 'is LR X delivered'. Returns matching consignment rows.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["cnNumber"] = new JObject { ["type"] = "string", ["description"] = "CN/LR number or part of it. Omit to list recent." },
                            ["status"] = new JObject { ["type"] = "string", ["enum"] = new JArray("Open", "Closed"), ["description"] = "Open = in progress, Closed = delivered/completed. Default Open." },
                        },
                        ["required"] = new JArray(),
                    },
                },
                new JObject
                {
                    ["name"] = "list_pending_deliveries",
                    ["description"] = "List deliveries pending POD (not yet received) for the user's branch, optionally filtered by text. Use for 'pending deliveries', 'what's awaiting POD'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["search"] = new JObject { ["type"] = "string", ["description"] = "Optional free-text filter (CN no, party, vehicle)." },
                        },
                        ["required"] = new JArray(),
                    },
                },
                new JObject
                {
                    ["name"] = "get_pending_counts",
                    ["description"] = "Pending-work counts for the user's branch: unsettled DRS, unsettled credit settlements, GDM pending for LHS (previous day), and unsettled cash invoices. Use for 'what's pending', 'how many DRS unsettled', 'pending settlements/cash'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject(),
                        ["required"] = new JArray(),
                    },
                },
                new JObject
                {
                    ["name"] = "get_customer_outstanding",
                    ["description"] = "Outstanding amount report for a specific customer over a date range. Requires the customer code. Use for 'what is customer P001080's outstanding', 'show outstanding for <customer>'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["customerCode"] = new JObject { ["type"] = "string", ["description"] = "The customer / party code (e.g. P001080). Required — ask the user if unknown." },
                            ["fromDate"] = new JObject { ["type"] = "string", ["description"] = "Start date yyyy-MM-dd. Default: 1 year ago." },
                            ["toDate"] = new JObject { ["type"] = "string", ["description"] = "End date yyyy-MM-dd. Default: today." },
                        },
                        ["required"] = new JArray("customerCode"),
                    },
                },
                new JObject
                {
                    ["name"] = "get_customer_booking_report",
                    ["description"] = "Booking (consignment) report for a specific customer over a date range. Requires the customer code. Use for 'bookings for customer X', 'what did <customer> book this month'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["customerCode"] = new JObject { ["type"] = "string", ["description"] = "The customer / party code. Required — ask the user if unknown." },
                            ["fromDate"] = new JObject { ["type"] = "string", ["description"] = "Start date yyyy-MM-dd. Default: 30 days ago." },
                            ["toDate"] = new JObject { ["type"] = "string", ["description"] = "End date yyyy-MM-dd. Default: today." },
                        },
                        ["required"] = new JArray("customerCode"),
                    },
                },
                new JObject
                {
                    ["name"] = "get_customer_billing_report",
                    ["description"] = "Billing (bill details) report for a specific customer over a date range: invoices/bills raised with amounts. Requires the customer code. Use for 'billing for customer X', 'what was billed to <customer>', 'bills raised for <customer> this month'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["customerCode"] = new JObject { ["type"] = "string", ["description"] = "The customer / party code. Required — ask the user if unknown." },
                            ["fromDate"] = new JObject { ["type"] = "string", ["description"] = "Start date yyyy-MM-dd. Default: 30 days ago." },
                            ["toDate"] = new JObject { ["type"] = "string", ["description"] = "End date yyyy-MM-dd. Default: today." },
                        },
                        ["required"] = new JArray("customerCode"),
                    },
                },
                new JObject
                {
                    ["name"] = "get_customer_payment_report",
                    ["description"] = "Payment report for a specific customer over a date range: payments received against the customer's account. Requires the customer code. Use for 'payments from customer X', 'what did <customer> pay', 'payment history for <customer>'.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["customerCode"] = new JObject { ["type"] = "string", ["description"] = "The customer / party code. Required — ask the user if unknown." },
                            ["fromDate"] = new JObject { ["type"] = "string", ["description"] = "Start date yyyy-MM-dd. Default: 30 days ago." },
                            ["toDate"] = new JObject { ["type"] = "string", ["description"] = "End date yyyy-MM-dd. Default: today." },
                        },
                        ["required"] = new JArray("customerCode"),
                    },
                },
                new JObject
                {
                    ["name"] = "search_indents",
                    ["description"] = "Search/look up indents (load / vehicle planning records) for the user by indent (LR) number, load id, or status. Use for 'status of indent X', 'find load 123', 'show open indents'. Returns matching indent rows.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["indentNumber"] = new JObject { ["type"] = "string", ["description"] = "Indent / LR number or part of it. Omit to list recent." },
                            ["loadId"] = new JObject { ["type"] = "string", ["description"] = "Optional load id to filter by." },
                            ["status"] = new JObject { ["type"] = "string", ["enum"] = new JArray("Open", "Closed"), ["description"] = "Open = in progress, Closed = completed. Default Open." },
                        },
                        ["required"] = new JArray(),
                    },
                },
                new JObject
                {
                    ["name"] = "check_ewaybill",
                    ["description"] = "Check whether an e-way bill number is already used on another consignment (CN) in the system. Use for 'is e-way bill 123456789012 already used', 'has this EWB been booked'. Returns a status (1 = already used, with a message) so you can warn the operator before they book it.",
                    ["input_schema"] = new JObject
                    {
                        ["type"] = "object",
                        ["properties"] = new JObject
                        {
                            ["ewayBillNo"] = new JObject { ["type"] = "string", ["description"] = "The 12-digit e-way bill number. Required." },
                        },
                        ["required"] = new JArray("ewayBillNo"),
                    },
                },
            };
        }

        /// <summary>Runs a tool by name. Returns a JSON string for the model's tool_result (never throws).</summary>
        public static string Execute(string name, string inputJson, AiUserScope scope, CoreSessionData core)
        {
            try
            {
                JObject args = string.IsNullOrWhiteSpace(inputJson) ? new JObject() : JObject.Parse(inputJson);
                switch (name)
                {
                    case "get_operations_summary": return getOperationsSummary(args, scope, core);
                    case "search_consignments": return searchConsignments(args, scope, core);
                    case "list_pending_deliveries": return listPendingDeliveries(args, scope, core);
                    case "get_pending_counts": return getPendingCounts(args, scope, core);
                    case "get_customer_outstanding": return customerReport(args, core, "GetOutstandingReport", -365);
                    case "get_customer_booking_report": return customerReport(args, core, "GetBookingReport", -30);
                    case "get_customer_billing_report": return customerReport(args, core, "GetBillDetails", -30);
                    case "get_customer_payment_report": return customerReport(args, core, "GetPaymentReport", -30);
                    case "search_indents": return searchIndents(args, scope, core);
                    case "check_ewaybill": return checkEwaybill(args, scope, core);
                    default: return err($"Unknown tool '{name}'.");
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeApiLog(LogType.Debug, "AiTools.Execute", $"{name}: {ex.Message}");
                return err("The tool could not complete. " + ex.Message);
            }
        }

        // ---- tools --------------------------------------------------------------------------------

        private static string getOperationsSummary(JObject args, AiUserScope scope, CoreSessionData core)
        {
            string range = (args["range"]?.ToString() ?? "7_DAYS").ToUpperInvariant();
            if (range != "TODAY" && range != "MONTH") range = "7_DAYS";

            // Same SP + params the Home dashboard uses (SendSessionData=false; branch/user passed explicitly).
            var parms = new JObject
            {
                ["BranchCode"] = scope.BranchCode,
                ["DepartmentCode"] = scope.DepartmentCode,
                ["FinancialYearCode"] = scope.FinancialYearCode,
                ["LoginUser"] = scope.UserCode,
                ["Range"] = range,
            };
            return runSp("lgt_sp_home_dashboard", parms, core, sendSession: false);
        }

        private static string searchConsignments(JObject args, AiUserScope scope, CoreSessionData core)
        {
            string cn = args["cnNumber"]?.ToString();
            string tab = args["status"]?.ToString();
            if (tab != "Closed") tab = "Open";

            // Same SP + params as the CN List / LR lookup (SendSessionData=false; branch passed explicitly).
            var parms = new JObject
            {
                ["sLrId"] = string.IsNullOrWhiteSpace(cn) ? "%" : cn.Trim(),
                ["dCreatedDate"] = JValue.CreateNull(),
                ["sConsignor"] = "-1",
                ["sConsignee"] = "-1",
                ["sLrOpsStatus"] = "-1",
                ["nLoginUser"] = scope.UserCode,
                ["TabChoice"] = tab,
                ["nUserLoginBranch"] = scope.BranchCode,
                ["dFromDate"] = JValue.CreateNull(),
                ["dToDate"] = JValue.CreateNull(),
            };
            return runSp("lgt_sp_lr_getSearchBrowseResult", parms, core, sendSession: false);
        }

        private static string listPendingDeliveries(JObject args, AiUserScope scope, CoreSessionData core)
        {
            string search = args["search"]?.ToString() ?? "";
            // SendSessionData=true: the SP gets @nLoginBranch/@nLoginUser automatically. A 90-day
            // window keeps the result bounded; bShowReceived=false => still-pending deliveries.
            var parms = new JObject
            {
                ["FromDate"] = DateTime.Now.AddDays(-90).ToString("yyyy-MM-dd"),
                ["ToDate"] = DateTime.Now.ToString("yyyy-MM-dd"),
                ["sUmbrellaSearchText"] = "%" + search.Trim() + "%",
                ["bShowReceived"] = "false",
            };
            return runSp("lgt_sp_ViewListForPODEntry", parms, core, sendSession: true);
        }

        private static string getPendingCounts(JObject args, AiUserScope scope, CoreSessionData core)
        {
            // Three confirmed branch-count SPs (all take {nLoginBranch}, SendSessionData=false).
            var branch = new JObject { ["nLoginBranch"] = scope.BranchCode };
            var agg = new JObject
            {
                ["unsettledDrs"] = runSpResult1("lgt_sp_GetUnSettledDRSCount", branch, core),
                ["unsettledCreditSettlement"] = runSpResult1("lgt_sp_GetCreditUnFinalSettlementCount", new JObject { ["nLoginBranch"] = scope.BranchCode }, core),
                ["pendingGdmForLhs"] = runSpResult1("lgt_sp_getPreviousDayGdmCountPendingForLhs", new JObject { ["nLoginBranch"] = scope.BranchCode }, core),
                ["unsettledCashInvoice"] = runSpResult1("lgt_sp_GetUnSettledCashInvoiceCount", new JObject { ["nLoginBranch"] = scope.BranchCode }, core),
            };
            return cap(agg.ToString(Formatting.None));
        }

        private static string searchIndents(JObject args, AiUserScope scope, CoreSessionData core)
        {
            string indent = args["indentNumber"]?.ToString();
            string loadId = args["loadId"]?.ToString();
            string tab = args["status"]?.ToString();
            if (tab != "Closed") tab = "Open";

            // Same SP + params as the Indent List search (SendSessionData=False; filters by login user).
            var parms = new JObject
            {
                ["sLoadId"] = string.IsNullOrWhiteSpace(loadId) ? JValue.CreateNull() : (JToken)loadId.Trim(),
                ["sLrId"] = string.IsNullOrWhiteSpace(indent) ? JValue.CreateNull() : (JToken)indent.Trim(),
                ["dCreatedDate"] = JValue.CreateNull(),
                ["sConsignor"] = JValue.CreateNull(),
                ["sConsignee"] = JValue.CreateNull(),
                ["sLrOpsStatus"] = JValue.CreateNull(),
                ["TabChoice"] = tab,
                ["bIsFromApp"] = "1",
                ["nLoginUser"] = string.IsNullOrWhiteSpace(scope.UserCode) ? "%" : scope.UserCode,
            };
            return runSp("lgt_sp_indent_getSearchBrowseResult", parms, core, sendSession: false);
        }

        private static string checkEwaybill(JObject args, AiUserScope scope, CoreSessionData core)
        {
            string ewb = args["ewayBillNo"]?.ToString()?.Trim() ?? "";
            if (string.IsNullOrEmpty(ewb)) return err("An e-way bill number is required. Ask the user for it.");
            // Same SP + params as CN entry's EWB-reuse check (SendSessionData=False; -1 = exclude no CN).
            var parms = new JObject { ["sEwayBillNo"] = ewb, ["nExcludeLrHead"] = -1 };
            return runSp("lgt_sp_lr_ewaybill_check", parms, core, sendSession: false);
        }

        /// <summary>CRM report SPs (GetOutstandingReport / GetBookingReport): {fromdt, todt, custcd}, customer-scoped.</summary>
        private static string customerReport(JObject args, CoreSessionData core, string sp, int defaultFromDays)
        {
            string cust = args["customerCode"]?.ToString()?.Trim() ?? "";
            if (string.IsNullOrEmpty(cust)) return err("A customer code is required for this report. Ask the user for it.");
            string from = normDate(args["fromDate"]?.ToString(), DateTime.Now.AddDays(defaultFromDays));
            string to = normDate(args["toDate"]?.ToString(), DateTime.Now);
            var parms = new JObject { ["fromdt"] = from, ["todt"] = to, ["custcd"] = cust };
            return runSp(sp, parms, core, sendSession: false);
        }

        private static string normDate(string? raw, DateTime fallback)
        {
            return DateTime.TryParse(raw, out var d) ? d.ToString("yyyy-MM-dd") : fallback.ToString("yyyy-MM-dd");
        }

        // ---- helpers ------------------------------------------------------------------------------

        private static string runSp(string sp, JObject parms, CoreSessionData core, bool sendSession)
        {
            ApiOutputWrap wrap = ToolsDataAccess.ExecuteProcedure(sp, parms.ToString(Formatting.None), core, sendSession);
            if (wrap == null || wrap.Result < 0)
                return err(wrap?.ErrorMsg ?? "The lookup failed.");

            // ExecuteProcedure returns result sets as oDataOutPackets["Result1"], ["Result2"], ...
            var payload = new JObject();
            try
            {
                if (wrap.oDataOutPackets != null)
                    foreach (var kv in wrap.oDataOutPackets)
                        payload[kv.Key] = kv.Value == null ? JValue.CreateNull() : JToken.FromObject(kv.Value);
            }
            catch { /* fall through to string form */ }

            string json = payload.HasValues ? payload.ToString(Formatting.None) : JsonConvert.SerializeObject(wrap.oDataOutPackets);
            if (json.Length > MaxResultChars)
                json = json.Substring(0, MaxResultChars) + "…(truncated; ask for a narrower range)";
            return json;
        }

        /// <summary>Runs an SP and returns only its first result set (Result1) as a JToken, or an error object.</summary>
        private static JToken runSpResult1(string sp, JObject parms, CoreSessionData core, bool sendSession = false)
        {
            try
            {
                ApiOutputWrap wrap = ToolsDataAccess.ExecuteProcedure(sp, parms.ToString(Formatting.None), core, sendSession);
                if (wrap == null || wrap.Result < 0) return new JObject { ["error"] = wrap?.ErrorMsg ?? "The lookup failed." };
                if (wrap.oDataOutPackets != null)
                    foreach (var kv in wrap.oDataOutPackets)
                        if (kv.Key == "Result1")
                            return kv.Value == null ? new JArray() : JToken.FromObject(kv.Value);
                return new JArray();
            }
            catch (Exception ex) { return new JObject { ["error"] = ex.Message }; }
        }

        private static string cap(string json) =>
            json.Length > MaxResultChars ? json.Substring(0, MaxResultChars) + "…(truncated; ask for a narrower range)" : json;

        private static string err(string message) => new JObject { ["error"] = message }.ToString(Formatting.None);

        // ---- structured result extraction (for the UI's table/chart/export) -----------------------

        private const int MaxUiRows = 200;

        private static readonly Dictionary<string, string> ToolTitles = new(StringComparer.OrdinalIgnoreCase)
        {
            ["search_consignments"] = "Consignments",
            ["search_indents"] = "Indents",
            ["list_pending_deliveries"] = "Pending deliveries",
            ["get_operations_summary"] = "Operations summary",
            ["get_customer_outstanding"] = "Customer outstanding",
            ["get_customer_booking_report"] = "Customer bookings",
            ["get_customer_billing_report"] = "Customer billing",
            ["get_customer_payment_report"] = "Customer payments",
        };

        /// <summary>
        /// Turns a tool's raw JSON result into a UI-friendly table: { title, columns[], rows[] }.
        /// Returns null when the result has no tabular rows (errors, scalar aggregates, empty sets),
        /// so the chat only shows a result card when there is something to show.
        /// </summary>
        public static JObject? ExtractResult(string resultJson, string toolName)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(resultJson)) return null;
                JToken root = JToken.Parse(resultJson);
                if (root.Type == JTokenType.Object && root["error"] != null) return null;

                // Find the first array of row-objects: prefer Result1, else the first array value.
                JArray? rows = null;
                if (root is JObject obj)
                {
                    rows = obj["Result1"] as JArray;
                    if (rows == null)
                        foreach (var p in obj.Properties())
                            if (p.Value is JArray arr && arr.Count > 0 && arr[0].Type == JTokenType.Object) { rows = arr; break; }
                }
                else if (root is JArray topArr) rows = topArr;

                if (rows == null || rows.Count == 0 || rows[0].Type != JTokenType.Object) return null;

                // Columns = ordered union of keys across the (capped) rows.
                var columns = new List<string>();
                var seen = new HashSet<string>();
                var outRows = new JArray();
                foreach (var r in rows.Take(MaxUiRows))
                {
                    if (r is not JObject ro) continue;
                    foreach (var p in ro.Properties())
                        if (seen.Add(p.Name)) columns.Add(p.Name);
                    outRows.Add(ro);
                }
                if (outRows.Count == 0 || columns.Count == 0) return null;

                return new JObject
                {
                    ["title"] = ToolTitles.TryGetValue(toolName, out var t) ? t : "Result",
                    ["columns"] = new JArray(columns),
                    ["rows"] = outRows,
                    ["rowCount"] = rows.Count,
                    ["truncated"] = rows.Count > MaxUiRows,
                };
            }
            catch { return null; }
        }
    }
}
