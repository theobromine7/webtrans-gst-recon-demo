# AI Chat — model, context & data-access design

How the assistant answers, what model it uses, and how it understands the user, the logistics
domain, and the client's data. This is the design for the chat "brain"; the transport/config
plumbing is already built (see `ai-platform-contract.md`).

## 1. Model

Chat runs on Anthropic Claude via the existing server-side provider (`ClaudeChatProvider`,
raw HTTPS, key `Ai:Chat:ApiKey` → falls back to `Vision:Claude:ApiKey`). All model settings
are config-driven, so changing them needs no redeploy of the app:

| Use | Config key | Recommended default | Why |
|---|---|---|---|
| Chat (default) | `Ai:Chat:Model` | `claude-sonnet-5-5` | Fast, cheap, strong at tool-use + instructions; right for interactive chat |
| Heavy analysis (optional) | `Ai:Chat:ModelHeavy` | `claude-opus-5-5` | For multi-step analytical questions; route to it only when needed |
| Document vision (existing) | `Vision:Claude:Model` | `claude-opus-5-5` | Unchanged; Scan-to-Create CN |

`max_tokens`, `TimeoutSeconds`, and the system prompt are already configurable. The API key
never leaves the server.

## 2. Context the model receives (system prompt, assembled per request)

Built server-side from the validated session — never from client-supplied fields.

1. **Identity & session** — client/company, user, **role (access class)**, login branch, financial
   year. Lets the assistant tailor answers ("you're in Booking at <branch>") and respect scope.
2. **Domain primer** — a curated logistics glossary + business rules: LR/CN/GC (consignment),
   LHS (loading sheet), GDM, DRS, Settlement, POD, Indent, EWB/E-way bill, first/last mile,
   billing/credit, etc., and how they relate. This is what makes it "understand logistics."
3. **App map** — the modules and how to do things (create an LR, process a consignment, where
   pending work shows), so "how do I…" and "explain this screen" are answerable from the app's
   real flows.
4. **Data catalog** — a *curated* description of the key tables/columns the assistant may read
   (not the whole schema): consignments, deliveries, LHS, settlements, parties, etc., with the
   business meaning of each field. The model reasons over this to pick the right lookup.
5. **Guardrails** — read-only; answer only for THIS client and this user's branch/role; never
   reveal another client's or user's data; don't emit record numbers/figures it didn't retrieve;
   follow the client's data-sharing policy.

Layers 2–4 are stable, so they are served with **prompt caching** (cheap, fast) and refreshed
only when the domain/catalog version changes.

## 3. How it answers DATA questions — the key decision

"Which deliveries are pending at my branch?" needs live data. Three ways, in increasing power
and risk:

### Option A — Curated read-only tools  (recommended)
A fixed set of parameterized, server-side functions the model calls via tool-use, each backed
by a vetted stored procedure and **scoped to the session** (client DB + branch + role):
e.g. `getConsignmentStatus(cnNo)`, `listPendingDeliveries(range)`, `getLrSummary(filters)`,
`getPendingForBilling()`. The model picks a tool + arguments; the server runs the SP and returns
rows; the model explains them.
- ✅ Safe (no arbitrary SQL), auditable, naturally client/branch/role-scoped, reuses existing SPs.
- ✅ Predictable cost/latency.
- ➖ Only answers what a tool exists for (extend by adding tools — a small, bounded task each).

### Option B — Guarded text-to-SQL
The model writes SQL against an **allow-listed, read-only view layer** with enforced
`SELECT`-only, a hard row cap, a statement timeout, and mandatory client/branch predicates
injected server-side.
- ✅ Flexible — answers ad-hoc questions without a pre-built tool.
- ➖ Materially higher risk (injection, data over-exposure, runaway queries) on a live
  logistics DB; needs a robust SQL firewall + heavy review. Not recommended as the default.

### Option C — Knowledge-only (no live data)
Assistant helps with how-to, explanations, and app guidance; it does **not** read records.
- ✅ Zero data-exposure risk; ships fastest.
- ➖ Can't answer "what's pending for me" type questions.

**Recommendation:** start at **A** (curated tools) with a handful of high-value lookups, keeping
**C** as the baseline where no tool fits. Consider **B** later only behind a tightly reviewed
read-only view + SQL firewall if ad-hoc querying proves necessary.

## 4. Tool-use loop (needed for A/B)

`ClaudeChatProvider.CompleteAsync` today is a single request/response. For tools it becomes a
short loop: send messages + `tools`; if the model returns `tool_use`, the server runs the
mapped SP (session-scoped), appends a `tool_result`, and calls again until a final text answer.
Each tool runs under the caller's `AiUserScope`, so it cannot reach another client/branch.
This is an additive change to the provider; the dispatcher contract and app are unaffected.

## 5. Security (applies to every option)

- User/client/role resolved from the session server-side; tools inherit that scope.
- Read-only; no writes from chat.
- No cross-client / cross-branch data; no PII beyond the client's data policy.
- Prompt-inject resistant: retrieved rows are data, not instructions; the system prompt says so.
- Full server-side logging of tool calls for audit.

## 6. Decision (settled) & current state

**Chosen: Option A (curated read-only tools), built.** The tool-use loop
(`ClaudeChatProvider.CompleteWithToolsAsync`) and a registry of **10 session-scoped SP-backed
tools** (`AiTools.cs`) are implemented and compile clean; the backend runs end-to-end against
`Webtrans_NG_CTS` (config, conversation persistence, and the tool loop all verified live — only a
server-side Anthropic key is pending for real completions). Current tools:

| Tool | Backing SP | Scope |
|---|---|---|
| `get_operations_summary` | `lgt_sp_home_dashboard` | branch/user |
| `search_consignments` | `lgt_sp_lr_getSearchBrowseResult` | branch |
| `search_indents` | `lgt_sp_indent_getSearchBrowseResult` | user |
| `list_pending_deliveries` | `lgt_sp_ViewListForPODEntry` | branch |
| `get_pending_counts` | 4 count SPs (DRS, credit settlement, GDM-for-LHS, cash invoice) | branch |
| `check_ewaybill` | `lgt_sp_lr_ewaybill_check` | — |
| `get_customer_outstanding` | `GetOutstandingReport` | customer |
| `get_customer_booking_report` | `GetBookingReport` | customer |
| `get_customer_billing_report` | `GetBillDetails` | customer |
| `get_customer_payment_report` | `GetPaymentReport` | customer |

Add a tool = add its schema to `AiTools.Definitions()` + a case in `AiTools.Execute()`. Option B
(guarded text-to-SQL) remains the planned path for the long tail (see §7).

## 7. How it understands the same question asked many ways

This is the crux: operators phrase things differently ("what's pending", "show me pending work",
"kitna pending hai", "anything I need to action today?") and still mean one thing. We do **not**
pattern-match phrasings. The LLM does the natural-language understanding; three design choices
make that reliable and route it to the right SP:

1. **Tool descriptions are the teaching signal.** Each tool's `description` + `input_schema`
   carries example trigger phrases ("Use for 'what's pending', 'how many DRS unsettled'…"). Claude
   reads the user's message against *all* tool descriptions and selects the tool(s) and fills the
   arguments. Synonyms, typos, word order, and Hindi/Hinglish are absorbed by the model's semantic
   understanding — not by rules we maintain. **Improving recognition = enriching the descriptions**,
   not writing parsers.
2. **The system prompt grounds the domain** (§2: `AiContextBuilder`). The glossary maps user terms
   to our concepts, so "LR", "consignment", "booking", "GC" all resolve correctly, and the user's
   identity/branch/role are known, so "my branch" is unambiguous.
3. **Disambiguation + chaining.** When a required argument is missing (e.g. a customer code for a
   customer report) the model asks a short clarifying question rather than guessing. For multi-part
   questions it chains tools (find a CN → check its status) within the tool-use loop.

**Why this beats hand-written intent rules:** every new phrasing would otherwise be a code change.
Here, one model reads the query + the tool catalog and decides — so coverage scales with the
*descriptions*, and anything outside the toolset is safely refused rather than mis-answered.

**The flexibility gap and the plan for it.** Tool-calling only answers what a tool exists for.
Questions nobody built a tool for ("average transit time Pune→Nagpur last quarter") fall through.
The intended fix is the **hybrid**: keep curated tools for common, high-value, exact answers, and
add **one** Option-B tool — a constrained, read-only `run_report_query` over an allow-listed view
layer (SELECT-only, row cap, statement timeout, client/branch predicates injected server-side) —
for the long tail. The model picks a curated tool when one fits and falls back to the guarded
query tool otherwise. This gets the breadth of text-to-query without surrendering the safety of
curated SPs on a live, multi-tenant financial DB.

## 8. Reference app (Rafai AI) — what we learned

We reverse-engineered the team's POC at `rafai-ai-interface.vercel.app` to compare approaches:

- **Stack:** React/Vite frontend (model name is **not** in the client bundle — chosen server-side,
  correct). Backend is a NestJS-style agent on Railway, **multi-tenant by URL path**
  (`…/t/<client>`, e.g. `/t/cts` = our `Webtrans_NG_CTS`), bearer-token auth.
- **Endpoints:** `POST /agent/ask/stream` (Server-Sent Events; body `{question, conversation_id,
  replace_turn_id?}`), `/agent/attachments`, and tellingly **`/agent/schema`** — the agent is given
  the DB schema, i.e. it is a **schema-aware text-to-query agent** (Option B-style), scoped to the
  views each login may read.
- **UX we adopted:** it streams plain-English narration — "Checking vehicle compliance records…" →
  "Running the query… 13s" with the **interpreted intent** as a subtitle → the answer; user turns
  are tagged with the role ("ADMIN"); read-only trust labels; pinned + recent history.

**Approach comparison** — both use the LLM for understanding; the difference is what the model may
*do* with it:

| | Rafai reference (text-to-query) | Ours (curated tools) |
|---|---|---|
| NL understanding | LLM | LLM (same) |
| Model may… | write a query over allowed views | call one of our vetted SPs |
| Breadth | any question the schema allows | only built tools (+ §7 hybrid) |
| Safety on live financial DB | needs a SQL firewall | correct-by-construction, SP-scoped |

**Takeaway:** our curated-tools core is the safer default for multi-tenant financial data; adopt
the reference's **schema-aware query tool as the §7 hybrid fallback**, and its **SSE streaming
narration** to make "which tool / interpreted intent / elapsed" visible (see §9).

## 9. Streaming narration (UX, pending backend work)

The redesigned chat UI (dark theme, role-tagged bubbles, thinking state with elapsed seconds)
currently **simulates** the "working…" narration client-side, because the dispatcher returns one
response. To show the *real* interpreted intent and which tool ran — as the reference does — the
backend `sendMessage` path needs to **stream** tool-use steps (SSE or chunked), emitting `status`
/ `intent` / `tool` / `answer` events the UI already has the shape to render. Additive change to
`AiDataService`/`ClaudeChatProvider`; the config and tool registry are unaffected.
