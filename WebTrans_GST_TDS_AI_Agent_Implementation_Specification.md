AI AGENT IMPLEMENTATION SPECIFICATION

WebTrans GST & TDS Integration, Reconciliation, Exception Resolution and Return Preparation

Document type: Product + Functional + Technical + Build Instructions

Owner: Rafai Technologies Pvt. Ltd. | Product: WebTrans | Version: 1.0 | Date: 07 December 2026

Commercial context: Target outsourced development budget ₹2,00,000; this document defines intended product behaviour, not a guarantee that every third-party filing API is available.

CONFIDENTIAL — Intended as the primary context document for an AI software-development agent.


# 0. Instructions to the AI coding agent

- First inspect the existing repository, solution structure, coding standards, authentication, tenant model, database access patterns, deployment model and existing WebTrans APIs. Do not create a parallel application blindly.
- Produce a repository assessment and implementation plan before modifying code. Identify actual frameworks, versions, database schemas, existing reusable components and constraints. Never assume a table, stored procedure, DLL or API exists until verified.
- Implement incrementally in small, testable milestones. After each milestone, build, run automated tests and report changed files, migrations, assumptions, blockers and test results.
- Never invent GSTN, GSP, Income Tax, TRACES or ERI API endpoints, credentials, request formats, filing permissions or sandbox capabilities. Use official provider documentation and approved credentials supplied by Rafai. If unavailable, implement an adapter interface and a clearly labelled mock/sandbox implementation.
- Never scrape government portals, bypass CAPTCHA/OTP/DSC, store user passwords insecurely, or automate a filing action contrary to provider terms.
- Never let an LLM calculate statutory tax, decide legal eligibility, post financial corrections or file returns autonomously. Deterministic, versioned rules and explicit human approval govern those actions.
- Preserve source data and audit history. Do not modify operational WebTrans invoices, receipts, payments or ledgers directly. Corrections must use approved WebTrans business APIs or an approved posting workflow.
- All screens and APIs must enforce tenant isolation and registration-level permissions. Treat all imported documents and AI outputs as untrusted input.
- When a requirement is ambiguous, record it as an open decision and implement a safe configurable boundary rather than guessing. Ask Rafai for the missing decision before irreversible actions.

# 1. Product vision and outcome

Build a reusable Tax Compliance Engine integrated into WebTrans. WebTrans remains the source of operational accounting transactions. The Tax Engine imports and normalizes relevant records, retrieves external tax statements through authorized providers, reconciles them, creates actionable exceptions, supports controlled corrections, reruns reconciliation, prepares returns and submits them only where authorized integrations exist.

Primary user experience: the finance user should work from a period-based dashboard and exception queue, not manually compare spreadsheets or inspect raw API payloads.


# 1.1 End-to-end business process

1. Select tenant, GST registration/TAN, financial year and tax period.
1. Synchronize relevant WebTrans sales, purchases, credit/debit notes, receipts, payments and TDS ledgers.
1. Validate and normalize source records; identify missing mandatory master data and duplicates.
1. Retrieve government/provider statements and filing status through configured authorized adapters.
1. Store an immutable source snapshot and provider response metadata.
1. Run deterministic matching and tax-rule validations.
1. Create exceptions for unmatched, partially matched, inconsistent or legally reviewable records.
1. Generate AI explanations and suggested next actions for eligible exceptions.
1. User investigates and proposes correction, external follow-up, timing-difference classification or approved carry-forward.
1. Authorized reviewer approves changes. Apply only through an approved WebTrans write-back/business API or a tax adjustment workflow.
1. Rerun impacted records and dependent totals; preserve prior runs and approval evidence.
1. Prepare draft returns from approved/reconciled data; run statutory and technical validations.
1. Authorized signatory reviews and explicitly authorizes submission.
1. Submit via supported provider workflow, track asynchronous status, store ARN/acknowledgement and immutable filing snapshot.

# 2. Scope and release boundaries


|Area|Initial scope|Important boundary|
|---|---|---|

|GST sales|WebTrans outward supplies vs GSTR-1; notes, amendments, duplicates, missing and tax mismatches|GSTR-1 data retrieval/submission depends on GSP permissions and API capability.|

|GST purchases|Purchase register vs GSTR-2B; supplier-wise/document-wise ITC matching|2B is a statement, not a return filed by taxpayer; ITC eligibility needs rule review.|

|GST liability|GSTR-1 vs GSTR-3B; liability and ITC summaries|Return computation must be deterministic and versioned.|

|TDS receivable|TDS recorded on customer receipts vs Form 26AS/available tax-credit statements|26AS may be deductor/period aggregate; invoice-level linkage may not exist.|

|TDS payable|Vendor/payee deductions vs challans, filed statements and available TRACES data|Do not assume 26AS is the source for the deductor’s payable reconciliation.|

|AI assistance|Explanation, likely cause, candidate match, follow-up draft|AI suggestion only; no autonomous tax decision or posting.|

|Filing|Prepare, validate, authorize and submit where provider capability is proven|Fallback: compliant file generation + assisted filing if API submission unavailable.|


# 3. Roles and permissions


|Role|Permissions|
|---|---|

|Accounts Executive|View assigned registrations/periods; sync; inspect exceptions; draft corrections; cannot approve own sensitive correction or file.|

|Accounts Manager|Review exceptions; approve permitted corrections; period review; cannot file unless separately granted.|

|Tax Manager / CA|Review tax treatment, adjustments, return draft and statutory exceptions; permissions configurable per tenant.|

|Authorized Signatory|Explicitly authorize and perform filing through approved provider flow; manage required authentication.|

|Auditor|Read-only access to granted registrations, snapshots, exception history and filing evidence.|

|Rafai Support|Restricted diagnostics and job metadata; no default access to financial content or correction/filing permissions.|

Enforce least privilege, tenant scope, registration scope, maker-checker rules, MFA for sensitive actions and server-side authorization on every endpoint. A UI-hidden button is not authorization.


# 4. Functional specification — common platform


## 4.1 Tenant and tax registration setup

- Tenant profile, legal name, timezone, base currency and WebTrans customer identifier.
- GST registrations: GSTIN, state, registration type, filing frequency, effective dates, return profile and provider connection.
- TAN/PAN and deductor/deductee profile; tax-year applicability and statement types.
- Multiple GSTINs/TANs per tenant; branch/business-unit mapping where required.
- Secure provider onboarding, consent status, token expiry and connection health. Never store plain-text passwords or OTPs.

## 4.2 Source extraction

- Use read-only SQL views, approved stored procedures or existing WebTrans APIs for extraction. Do not query undocumented tables until schema review and approval.
- Support full initial load and incremental extraction using reliable modified timestamp/change sequence; include overlap window and deduplication to avoid missed updates.
- Record source system, source table/API, source primary key, last modified timestamp, extraction batch and source payload hash.
- Validate required fields; quarantine invalid records with clear data-quality exceptions instead of silently dropping them.
- Support retryable background jobs, pagination, throttling and checkpoint resume.

## 4.3 Reconciliation run lifecycle

CREATED → SOURCE_SYNC → EXTERNAL_SYNC → NORMALIZATION → MATCHING → RULE_VALIDATION → EXCEPTION_GENERATION → AI_ENRICHMENT → REVIEW → APPROVED/CORRECTED → RECONCILED → PERIOD_REVIEWED

Runs must be immutable snapshots. A new run references the prior run and records changed source records, changed external records, rule version and code version. Do not overwrite historical results.


## 4.4 Exception statuses


|Status|Meaning|
|---|---|

|DETECTED|Engine identified a difference.|

|ASSIGNED|Owner assigned.|

|UNDER_REVIEW|User investigating.|

|CORRECTION_PROPOSED|Proposed field or accounting adjustment awaiting approval.|

|APPROVED|Authorized reviewer approved.|

|APPLIED|Approved change applied through authorized workflow.|

|RECONCILED|Subsequent run resolved the issue.|

|CLOSED|Reviewed and closed with evidence.|

|TIMING_DIFFERENCE|Valid period timing difference, with reason and follow-up period.|

|EXTERNAL_ACTION_PENDING|Supplier/customer/deductor action required.|

|APPROVED_CARRY_FORWARD|Approved unresolved item carried forward.|

|DISPUTED|Disputed treatment requiring tax review.|

|STATUTORY_BLOCKER|Cannot proceed until statutory/data issue resolved.|

“100% reconciliation” means every item is matched or explicitly classified with an approved disposition. It does not mean force-matching records or hiding genuine timing differences.


# 5. GST process — detailed


## 5.1 GST source records


|Record|Minimum data fields|
|---|---|

|Sales invoice|Tenant, GSTIN, WebTrans ID, invoice number/date, customer GSTIN, customer name, place of supply, supply type, taxable value, rate, CGST, SGST, IGST, cess, reverse-charge flag, document status.|

|Purchase invoice|Supplier GSTIN/PAN, supplier name, invoice number/date, taxable value, tax breakup, expense category, ITC eligibility category, RCM flag, payment/booking date, source ID.|

|Credit/debit note|Note number/date/type, original invoice reference, party GSTIN, taxable/tax adjustment, reason, reporting period.|

|Master data|GSTIN, legal/trade name, state, registration type/status, tax treatment and effective dates.|

|Ledger/return totals|Tax liability, ITC, reversals/reclaims, cash/credit ledger references and tax paid, where accessible.|


## 5.2 Sales vs GSTR-1

1. Extract outward supplies and notes for the selected GSTIN and period.
1. Retrieve GSTR-1/available outward-supply data from authorized provider.
1. Normalize invoice identifiers, dates, GSTINs, supply type, place of supply, taxable value and tax components.
1. Match exact documents first; then normalized identifiers and approved tolerances.
1. Identify WebTrans-only invoices, portal-only invoices, duplicate portal reporting, taxable-value differences, rate/tax breakup differences, wrong GSTIN/place of supply, cancelled/amended documents and period differences.
1. Show source document and portal evidence; propose correction or filing adjustment only after review.
1. After correction, rerun the affected period and recalculate return summaries.

## 5.3 Purchases vs GSTR-2B

1. Extract purchase register and relevant WebTrans expense/ITC records.
1. Retrieve GSTR-2B for the GSTIN and tax period through authorized provider.
1. Match supplier GSTIN, normalized invoice/debit-credit note number, date, taxable value and tax components.
1. Classify matched, missing in 2B, missing in books, duplicate, amount/tax mismatch, supplier GSTIN mismatch, period mismatch and credit note mismatch.
1. Calculate potential ITC differences separately from legal eligibility. Apply effective-dated ITC rules and require tax-user approval for blocked/reversed/reclaimed classifications.
1. Support supplier-wise missing-document reports and follow-up draft generation.

## 5.4 GSTR-3B preparation

- Build return summaries from approved outward supply, reverse-charge, ITC, reversal/reclaim and other applicable tax data.
- Compare derived summaries against available GSTR-1, GSTR-2B and WebTrans ledgers.
- Display reconciliation bridge: opening/previous adjustments, current period transactions, reversals, eligible ITC, liability, payments and proposed return figures.
- Show every manual override with reason, actor, timestamp and approval.
- Never infer missing tax treatment from AI. Rules must be tax-year and effective-date versioned and reviewed by a qualified tax owner.

## 5.5 GST exception examples


|Exception code|Condition|Suggested handling|
|---|---|---|

|GST_MISSING_PORTAL|Books invoice absent from portal data|Supplier/customer filing follow-up; check reporting period.|

|GST_MISSING_BOOKS|Portal invoice absent from purchase books|Investigate unbooked invoice; do not auto-create bill.|

|GST_GSTIN_MISMATCH|Party GSTIN differs|Verify source document and master; approval required.|

|GST_TAXABLE_VALUE_DIFF|Taxable values differ|Compare invoice lines, discounts, rounding and amendments.|

|GST_TAX_COMPONENT_DIFF|CGST/SGST/IGST/cess differs|Re-evaluate place of supply and tax classification.|

|GST_DUPLICATE|Potential duplicate document|Compare source IDs and original invoice references.|

|GST_ITC_REVIEW|ITC eligibility uncertain/restricted|Route to tax reviewer; never AI-auto-approve.|

|GST_PERIOD_DIFF|Same document reported in different period|Track as timing/amendment item.|


# 6. TDS process — detailed


## 6.1 TDS receivable (tax deducted by customers from WebTrans income)

1. Extract customer receipts, invoices, customer/deductor master, TDS section if recorded, deduction date, gross amount and TDS receivable ledger postings.
1. Retrieve/import Form 26AS or other permitted tax-credit statement through an authorized channel and user consent.
1. Normalize deductor TAN/PAN, assessment/tax year, quarter/period, section, gross amount, TDS amount, booking/credit date and statement identifiers where present.
1. Match exact tax-credit records; then support aggregate matching by deductor, period, section and amount. One-to-many and many-to-one matching are required.
1. Flag credit missing, short credit, excess credit, wrong TAN, period mismatch, duplicate credit, incorrect section and unmatched book entry.
1. Generate customer follow-up draft including relevant invoice/receipt references, but do not claim invoice-level portal linkage where statement data is aggregated.
1. Track external correction/revised statement status; rerun reconciliation when refreshed tax-credit data arrives.

## 6.2 TDS payable (tax deducted by WebTrans customer from payees)

1. Extract vendor/payee bills, advances, payment vouchers, payee PAN, payee category, applicable section, deduction base, rate, threshold facts, deduction amount/date and ledger posting.
1. Run effective-dated, configurable statutory rules for the relevant tax year; include exemptions, declarations and threshold aggregation where applicable.
1. Compare expected deduction with actual WebTrans deduction; identify non-deduction, short/excess deduction and potential late deduction/deposit.
1. Reconcile deducted amounts with challan/CIN, BSR code, challan date, serial number, amount, minor head and tax period as available.
1. Reconcile statement records and processing/default data from the authorized filing provider/TRACES where available.
1. Prepare tax-year-specific statement data and correction files. Validate using official utility/provider validation where supported.
1. Require reviewer approval and authorized signatory action before submission. Store acknowledgement, token/receipt, processing result and defaults.
Form 26AS is primarily relevant to tax credits received by the deductee. It is not a complete source for the deductor’s TDS payable/challan reconciliation. Use challan, deduction statement and authorized TRACES/provider data for payable-side checks. Support statutory form changes by tax year; do not hard-code only legacy form numbers.


## 6.3 TDS exception examples


|Exception code|Condition|Suggested handling|
|---|---|---|

|TDS_CREDIT_MISSING|Books show receivable but no tax credit statement match|Follow up with deductor; verify PAN/TAN and tax year.|

|TDS_CREDIT_SHORT|Statement credit lower than books|Show difference; request deductor correction or investigate booking.|

|TDS_CREDIT_DUPLICATE|Duplicate statement credit candidate|Require evidence and review.|

|TDS_CHALLAN_UNMATCHED|Deduction/payment not linked to challan|Check CIN, date, amount and period.|

|TDS_SHORT_DEDUCTION|Actual deduction below configured expected amount|Review applicable section, threshold, PAN and exemptions.|

|TDS_LATE_DEPOSIT_RISK|Potential deposit delay|Calculate only using validated dates/rules; route to tax reviewer.|

|TDS_RETURN_DEFAULT|Provider/TRACES reports default/error|Show official code and corrective workflow.|


# 7. Matching engine

Matching must be deterministic, explainable and reproducible. AI may rank candidate matches but may not convert a candidate into a confirmed match without deterministic criteria or user approval.


|Stage|Rule|Output|
|---|---|---|

|1 Exact|Exact registration/party ID, document reference, period and amount/tax within exact precision|EXACT_MATCH|

|2 Normalized|Normalize case, whitespace, separators, leading zeros only under configured rules; compare date/party/amount|NORMALIZED_MATCH|

|3 Tolerance|Apply tenant- and tax-type-approved rounding tolerance|TOLERANCE_MATCH|

|4 Aggregate|One-to-many/many-to-one grouping with consistent party, period, section and aggregate amount|AGGREGATE_MATCH|

|5 AI candidates|LLM/embedding/fuzzy ranking with evidence and confidence|SUGGESTED_MATCH — review required|

|6 No match|No acceptable candidate|EXCEPTION|

- Do not strip meaningful invoice characters or merge documents solely on similar amounts.
- Store match method, rule ID/version, matched source IDs, confidence (if AI), amount difference and explanation.
- Prevent one source document from being consumed by multiple matches unless an explicitly supported allocation model permits it.
- Support partial allocation and residual balance with explicit links.
- Tolerance values must be configurable, documented and approved; never invent a universal tolerance.

# 8. AI service requirements

- Input only the minimum necessary structured fields and masked identifiers; do not send full PAN/GSTIN or sensitive customer data to an external model unless approved and contractually protected.
- Prompt must instruct model to use only supplied evidence, identify missing information, avoid legal conclusions and return structured JSON.
- Return: probable_cause, explanation, candidate_matches, recommended_action, confidence, evidence_refs, missing_information and human_review_required.
- Validate model output against a strict schema. Treat prompt injection inside invoices, vendor descriptions and portal text as untrusted data.
- Confidence is advisory and cannot waive approval. Low confidence or statutory impact routes to tax expert.
- Log model/provider, model version, prompt template version, input reference/hash, output, latency and reviewer feedback according to retention policy.
- AI may draft vendor/customer follow-ups and summarize recurring exception patterns. It may not send messages automatically unless a separate user-approved integration is implemented.
Example AI output (illustrative only):

{

"probable_cause": "Taxable value differs between source records",

"explanation": "The source invoice shows a different taxable base.",

"recommended_action": "Compare the original invoice and approved discount treatment.",

"confidence": 0.82,

"evidence_refs": ["source:INV-1001", "portal:doc-778"],

"human_review_required": true

}


# 9. Correction and re-reconciliation

1. User opens exception and sees side-by-side source values, external values, difference, evidence and AI suggestion.
1. User selects an action: correct WebTrans source through approved workflow; request external party correction; classify timing difference; mark disputed; or request tax review.
1. For source correction, create a proposed change with before/after values, reason and evidence.
1. Maker submits; authorized checker approves or rejects. Self-approval is disabled for configured sensitive changes.
1. Approved change is applied using WebTrans API/business layer. Store returned transaction ID/version.
1. Trigger incremental reconciliation for affected records and all dependent aggregates/return calculations.
1. If resolved, close with link to the new reconciliation run. If not, update exception with remaining difference; preserve history.
1. Any change after return approval invalidates the approval and requires a new review. A filed return is never silently overwritten; use statutory amendment/correction workflow.

# 10. Return preparation and filing workflow

DRAFT → DATA_VALIDATION → TAX_VALIDATION → RECONCILIATION_REVIEW → MAKER_APPROVAL → CHECKER_APPROVAL → SIGNATORY_AUTHORIZATION → PROVIDER_SUBMISSION → PROCESSING → FILED / REJECTED / ACTION_REQUIRED

- Draft returns must be generated from a frozen reconciliation snapshot and identified rule version.
- Show a reconciliation bridge from source transactions to each return summary field. Every total must be drillable to source records.
- Pre-submit validations include mandatory fields, registration, period, totals, arithmetic, duplicate documents, unresolved blockers and provider-specific schema validation.
- Allow unresolved exceptions only when classified with approved disposition and not blocking under the configured statutory rules.
- Submission must be idempotent. Before retrying uncertain submission, query provider status using the provider reference/idempotency key to avoid duplicate filing.
- Store exact request payload or secure payload reference, hash, provider response, timestamps, user approvals, acknowledgement/ARN and filed return snapshot.
- Do not mark as FILED merely because an API returned HTTP success; verify provider/portal filing status and acknowledgement.
- Handle asynchronous submission, OTP/DSC/EVC steps and user interaction exactly as permitted by provider.

# 11. Proposed application architecture


|Layer|Suggested implementation|Responsibilities|
|---|---|---|

|Frontend|Existing Angular app / module|Dashboard, reconciliation views, exception workbench, approvals, return preparation.|

|Tax API|ASP.NET Core service compatible with verified solution version|Authentication integration, business workflows, APIs, validation, permissions.|

|WebTrans connector|Read-only APIs/views/stored procedures|Extract source transactions, mappings, incremental sync, approved write-back adapter.|

|Tax database|SQL Server separate schema/database|Normalized records, snapshots, matches, exceptions, rule versions, filing/audit.|

|Job processor|Existing scheduler or durable background worker|Sync, reconciliation, AI enrichment, return validation, status polling.|

|Provider adapters|Interface-based integrations|GSP, income-tax/ERI/TDS provider, TRACES/filing intermediary.|

|AI adapter|Provider-neutral service|Explanations and candidate ranking only.|

|Observability|Structured logs, metrics, tracing|Job failures, latency, provider status, alerts and audit diagnostics.|

Do not introduce a new message broker, microservice fleet or database engine unless repository assessment demonstrates need and Rafai approves the operational cost. A modular monolith plus durable background jobs may be the right first release.


# 12. Proposed data model


|Entity/table|Key fields / purpose|
|---|---|

|TaxTenant|TenantId, WebTransTenantKey, status, settings.|

|TaxRegistration|RegistrationId, TenantId, GSTIN/TAN/PAN, type, state, effective dates.|

|TaxProviderConnection|Provider, registration, consent, encrypted token reference, expiry, status.|

|TaxSourceMapping|Tenant, source entity/field, normalized field, transform, version.|

|TaxImportBatch|BatchId, tenant, source, period, status, cursor, counts, error.|

|TaxTransaction|Normalized transaction header, source ID, type, party, date, period, taxable amount, tax amounts, hash.|

|TaxTransactionLine|Line-level description, classification, rate, taxable base, tax components.|

|GSTPortalDocument|Provider document ID, registration, period, supplier/customer GSTIN, invoice data, source snapshot.|

|TDSCreditRecord|Deductor TAN, deductee PAN reference, tax year/period, section, gross amount, TDS amount, statement reference.|

|TDSDeduction|Payee reference, section, base, rate, expected/actual deduction, date.|

|TDSChallan|CIN components, payment date, amount, tax head, matching state.|

|ReconRun|Run ID, tenant, registration, module, period, source snapshot, rule/code version, status.|

|ReconMatch|Run ID, match group, source IDs, external IDs, match method, difference.|

|TaxException|Exception ID, code, severity, values, owner, status, reason, first/last seen.|

|TaxCorrection|Before/after values, action, evidence, maker, checker, approval, applied source version.|

|TaxRuleVersion|Tax type, jurisdiction, effective date range, rule ID, configuration, reviewer.|

|TaxReturn|Return type, registration, period, draft version, totals, validation state, snapshot ID.|

|TaxSubmission|Return ID, provider ref, idempotency key, payload hash, status, ARN/ack, response reference.|

|TaxAuditEvent|Actor, tenant, action, object, before/after reference, timestamp, correlation ID.|

Use DECIMAL(19,4) or a documented precision appropriate to source/return requirements; never use float/double for money. Store timestamps in UTC and display tenant timezone. Apply tenant and registration scoping to every query. Define retention and deletion policies with legal review.


# 13. Internal API contract (proposed, not existing endpoints)


|Method + route|Purpose|
|---|---|

|POST /api/tax/v1/sync|Start WebTrans source extraction.|

|POST /api/tax/v1/providers/{provider}/sync|Fetch external statement/status through adapter.|

|POST /api/tax/v1/reconciliation/run|Start GST/TDS reconciliation.|

|GET /api/tax/v1/reconciliation/{runId}|Get run status and summary.|

|GET /api/tax/v1/exceptions|Filter/paginate exceptions.|

|GET /api/tax/v1/exceptions/{id}|Get exception and evidence.|

|POST /api/tax/v1/exceptions/{id}/suggest|Request AI explanation/suggestions.|

|POST /api/tax/v1/corrections|Create correction proposal.|

|POST /api/tax/v1/corrections/{id}/approve|Approve/reject with reason.|

|POST /api/tax/v1/returns/prepare|Prepare draft return from frozen run.|

|POST /api/tax/v1/returns/{id}/validate|Run technical/statutory/provider validation.|

|POST /api/tax/v1/returns/{id}/authorize|Record authorized signatory approval.|

|POST /api/tax/v1/returns/{id}/submit|Submit through configured provider if supported.|

|GET /api/tax/v1/returns/{id}/status|Get authoritative provider/filing status.|

All endpoints require authenticated tenant context, registration authorization, input validation, correlation IDs, idempotency where applicable, pagination and audit events. These are proposed internal routes; align to existing WebTrans route conventions after repository inspection.


# 13.1 Example reconciliation request

{

"registrationId": "<configured-registration-id>",

"module": "GST_PURCHASE",

"financialYear": "<tax-year>",

"taxPeriod": "<period>",

"externalStatement": "GSTR2B",

"mode": "INCREMENTAL"

}

Do not use fabricated production IDs or hard-coded tenant values. Resolve tenant from authenticated context; validate registration ownership server-side.


# 14. Provider integration gate and fallback

Before implementing a government adapter, vendor/Rafai must verify provider identity, authorization, API documentation, supported operations, sandbox availability, production onboarding, consent/authentication, rate limits, costs and legal terms. Build an interface such as IGstProviderAdapter / ITdsProviderAdapter, with capability discovery per operation.


|Capability|Must verify independently|
|---|---|

|Fetch statement|Which GST/TDS statement, period, registration, format, pagination and refresh availability?|

|Prepare payload/file|Which return/statement schema and tax-year format?|

|Validate|Provider pre-validation vs official utility validation; exact error codes?|

|Submit/upload|Does API accept payload/file? Is this upload only or final filing?|

|Authorize/file|OTP/EVC/DSC/signatory flow and permitted interaction?|

|Status/acknowledgement|How is final filed status verified? ARN/token/receipt?|

|Correction/amendment|What correction process, period and constraints are supported?|

If a capability is not proven, expose it as NOT_SUPPORTED or ASSISTED_WORKFLOW. Do not display a fake “Filed” status. Keep provider-specific code behind adapters and store provider/version metadata.


# 15. Security, privacy and audit

- TLS for all network calls; encryption at rest for database backups and sensitive fields; secrets vault/key management for provider tokens.
- Never log passwords, OTPs, access tokens, full PAN/GSTIN unnecessarily or complete sensitive payloads. Mask identifiers in UI/logs based on role.
- Strict tenant and registration-level authorization; test horizontal privilege escalation and IDOR cases.
- Maker-checker for corrections and filing; configurable separation of duties; record user, timestamp, reason, evidence and approval.
- AI provider must be approved; review data residency, retention, no-training commitments, subprocessors and contractual terms before sending tax data.
- Audit logs append-only to application roles; corrections are new events/versions, not destructive updates.
- Define backup, restore, incident response, data retention, export and customer offboarding policies.
- Perform dependency scanning, secure code review, API security tests and penetration testing appropriate to deployment.

# 16. Non-functional and performance requirements


|Requirement|Target / rule|
|---|---|

|Reconciliation throughput|Target 100,000 normalized records within 5 minutes in agreed benchmark environment, excluding external provider latency.|

|UI response|95% of standard paginated dashboard/exception queries under 3 seconds under agreed test load.|

|Reliability|Retry-safe jobs; no duplicate transaction import, posting or filing.|

|Availability|Agree service target based on hosting model; third-party provider uptime excluded and reported separately.|

|Scalability|Incremental extraction, paging, batching, indexing and configurable concurrency.|

|Recovery|Documented backup/restore and job resume; no loss of approved audit trail.|

|Compatibility|Verify actual WebTrans/.NET/Angular/SQL versions during discovery; do not upgrade legacy runtime without approval.|

|Accessibility/usability|Clear labels, status explanations, keyboard-usable controls and exportable exception reports.|


# 17. Build plan and agent execution sequence


|Sprint / stage|Build tasks|Exit criteria|
|---|---|---|

|0 Discovery|Inspect repo, DB, deployment, auth, tenants, APIs; provider feasibility; sample data mapping; architecture decision record.|Repository map, schema map, open questions, provider capability matrix, approved plan.|

|1 Foundation|Tax module skeleton, tenant/registration config, DB migrations, auth policies, audit, job infrastructure.|Build succeeds; migrations and tenant security tests pass.|

|2 WebTrans ingestion|Read-only extraction adapter, mapping, incremental sync, validation, import batch dashboard.|Sample sales/purchase/receipt/payment records imported idempotently.|

|3 GST reconciliation|Portal adapter interface/mock, GSTR-1 and 2B normalization, matching, exceptions, GST dashboards.|GST fixtures and reconciliation tests pass.|

|4 TDS reconciliation|26AS credit import, TDS receivable aggregate matching, payable register/challan model and rules interface.|TDS fixtures and aggregation tests pass.|

|5 AI workbench|Structured AI suggestion service, evidence references, confidence, correction proposal/approval and rerun.|AI cannot post/file; human approval and audit tests pass.|

|6 Returns|GSTR-1/3B draft bridge, TDS statement generation, provider validation/submission adapter only where proven.|Draft totals trace to source; supported provider flow demonstrated.|

|7 Hardening|Performance, security, UAT, operational monitoring, docs, deployment and pilot.|Acceptance suite passes; source and handover complete.|

Do not start all stages in parallel before the foundation and source mapping are stable. Each stage must deliver a working, reviewable increment.


# 18. Test strategy and acceptance criteria


## 18.1 Test layers

- Unit tests for normalization, tax arithmetic, date/period logic, matching rules, tolerances and status transitions.
- Integration tests for SQL repositories, WebTrans connector, provider adapters, background jobs and API authorization.
- Contract tests against official provider sandbox/schema fixtures where available.
- Golden dataset tests with expected match groups, exception codes and return totals approved by Rafai/tax reviewer.
- Security tests for tenant isolation, role escalation, secrets leakage, prompt injection and unsafe file upload.
- Performance tests with representative volumes and concurrency.
- UAT with anonymized real-world edge cases, including amendments, cancellations, duplicate invoices, split invoices, aggregate TDS credits and late external reporting.

## 18.2 Acceptance checklist

- 100% of approved exact-match test fixtures match correctly; false-positive match rate is measured and reported.
- Missing portal invoice, missing books invoice, GSTIN mismatch, taxable value mismatch, tax component mismatch, duplicate and period difference are correctly identified.
- TDS receivable aggregate/partial match and short-credit cases are correctly identified.
- TDS payable deduction-vs-challan mismatch and potential short deduction are correctly flagged using configured rule fixtures.
- Corrections require approval, use authorized write-back and create immutable before/after audit events.
- Rerun resolves changed records without erasing previous run history or duplicating unchanged records.
- Return draft totals reconcile to source transaction drill-down and carry rule/snapshot version.
- Submission retry cannot create duplicate filing; filed state is verified from authoritative response/status.
- No critical tenant-isolation/security defects; no unsupported provider action presented as available.
- All agreed source, migrations, tests, API docs, deployment/runbook and user documentation delivered.

# 19. Error handling and operational states


|Failure|Required behaviour|
|---|---|

|Provider timeout/rate limit|Retry with bounded exponential backoff; respect provider limits; preserve job state.|

|Invalid/expired consent|Mark connection action required; never retry indefinitely; notify authorized user.|

|Malformed provider payload|Quarantine payload, log correlation ID, fail batch safely; do not silently skip.|

|Partial page retrieval|Persist checkpoint and resume; mark snapshot incomplete until all pages fetched.|

|AI unavailable|Reconciliation continues; exception created without AI suggestion.|

|Source schema changed|Fail fast with diagnostic; do not guess column mappings.|

|Submission timeout/unknown|Query provider status before retry; prevent duplicate filing.|

|Return rejected|Store official error, mark ACTION_REQUIRED/REJECTED, allow correction and new version.|


# 20. Reporting

- Period dashboard: total source records, matched, exceptions, approved carry-forward, pending external action and blockers.
- GST: sales-vs-GSTR-1 summary, purchase-vs-2B summary, ITC bridge, GSTR-1 vs 3B difference, supplier-wise missing invoices.
- TDS receivable: deductor-wise book TDS vs tax credit, short/missing credits, follow-up aging.
- TDS payable: payee/section-wise expected vs deducted, challan allocation, statement defaults and due-date risk.
- Exception ageing, owner workload, repeated supplier/customer issues, correction history and period-close report.
- Return filing register: draft/approved/submitted/processing/filed/rejected, acknowledgement and payload snapshot reference.

# 21. Deliverables and handover

- Source code for frontend, backend, adapters, AI orchestration, database scripts and tests.
- Database schema diagram, data dictionary, migration/rollback scripts and source mapping documentation.
- Internal API OpenAPI/Swagger specification and provider capability matrix with evidence.
- Architecture diagram, sequence diagrams, configuration guide and environment variable/secrets inventory (without secrets).
- Build and deployment instructions for agreed IIS/customer-hosted or central hosting model.
- Operational runbook: jobs, retries, alerts, provider expiry, backup/restore and incident response.
- User guide for accounts staff, reviewers and authorized signatories.
- Automated tests, sample anonymized fixtures, UAT evidence and performance/security reports.
- Knowledge transfer and 90-day defect warranty after production acceptance.

# 22. Commercial and scope assumptions

Project target budget is ₹2,00,000 one-time development cost, excluding applicable GST. This is a constrained budget and requires reuse of existing WebTrans components and a tightly controlled first release. Provider/GSP/ERI/TRACES intermediary fees, hosting, AI usage, licenses and statutory utility charges must be itemized and approved separately. Vendor must identify what is feasible within this cap and must not silently omit required functionality.

Indicative target schedule: 12–14 weeks, subject to access to WebTrans test environment, sample data, provider documentation/sandbox, credentials and tax-domain review. Payments and acceptance milestones are governed by the separate vendor agreement/RFP.


# 23. Open decisions — do not guess


|Decision required from Rafai|Why it matters / safe interim approach|
|---|---|

|Central service vs customer-hosted full service|Impacts connector, networking, secrets, updates and support. Start with architecture supporting outbound connector; confirm deployment target.|

|Exact WebTrans schema and supported extraction APIs|Must inspect repository and DB. Use adapter/mapping layer; no guessed SQL.|

|Existing auth/tenant identifier|Reuse current identity and tenant scope after verification.|

|GST GSP and TDS/ERI provider selection|Blocks real portal integration and filing. Build interfaces/mock until selected and credentials available.|

|Which GST/TDS operations available by API|Create capability matrix; unsupported operations become assisted workflow.|

|Tax expert-approved rules and tolerance policy|No universal tax rates/thresholds hard-coded. Require reviewed, effective-dated configuration.|

|Tax year/form transition handling|Support versioned schemas and old-period corrections; validate with official provider.|

|AI provider, privacy and model budget|No external transmission until approved; support no-AI fallback.|

|Correction write-back policy|Default to proposed correction and approval; never direct DB update.|

|Pilot customer, registrations and UAT dataset|Needed to define acceptance and production readiness.|


# 24. Definition of done

The project is done only when the agreed modules build and deploy in the target WebTrans environment; source ingestion is repeatable and auditable; GST/TDS reconciliation fixtures pass; exception review/correction/approval/rerun works; return drafts are traceable to source records; all supported provider operations are demonstrated with evidence; unsupported operations are clearly labelled assisted workflows; tenant/security tests pass; and Rafai receives all source code, scripts, documentation and knowledge transfer.


# Appendix A — Agent startup prompt

You are the implementation agent for Rafai Technologies’ WebTrans GST & TDS Tax Compliance Engine. Treat this specification as the product contract.

Before coding: inspect the repository, solution versions, authentication/tenant model, SQL schema, existing APIs, deployment topology and reusable UI components. Produce a concise repository assessment, actual data-source mapping, provider capability matrix, architecture decision record, risks and phased implementation plan. Do not invent existing classes, tables, APIs or government endpoints.

Implement one milestone at a time. For each milestone: list files changed, migrations, API contracts, tests run, test results, assumptions, security implications and unresolved questions. Run build and tests before declaring completion.

Use deterministic, effective-dated tax rules for calculations and reconciliation. AI is advisory only. Require human approval for corrections and filing. Never bypass provider authentication, scrape portals, store credentials insecurely, directly overwrite financial records or claim a return is filed without authoritative confirmation.

When a requirement or external API capability is unverified, stop at a safe interface/mock and report exactly what evidence or decision is required. Preserve tenant isolation, idempotency and immutable audit history throughout.


# Appendix B — Suggested sample data fixtures

- GST exact match: same GSTIN, invoice, period, taxable value and tax components.
- GST missing in 2B: WebTrans purchase exists, portal statement does not contain document.
- GST amount mismatch: same invoice identity but different taxable value/tax amount.
- GST duplicate: two source or portal rows map to same invoice identity.
- TDS receivable aggregate: multiple receipts under one deductor/period reconcile to one aggregate credit.
- TDS receivable short credit: books show ₹10,000, statement shows ₹8,000; difference ₹2,000.
- TDS payable challan: multiple deduction records allocated to one challan with residual balance.
- TDS section/threshold edge cases: tax expert-approved fixture set by tax year.
- Provider failure: timeout, expired consent, malformed response, pagination failure and uncertain submit status.