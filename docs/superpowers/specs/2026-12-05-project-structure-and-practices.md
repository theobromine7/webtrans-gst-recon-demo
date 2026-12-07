# Webtrans — Project Structure, Frameworks & Practices

**Date:** 05-Dec-2026
**Purpose:** A working map of the repository and the conventions a new module (e.g. GST/TDS
reconciliation) must follow.
**Companion document:** `docs/superpowers/specs/2026-12-05-gst-tds-reconciliation-requirements.md`

---

## 1. Repository at a glance

| Folder | What it is | Size (files) |
|---|---|---|
| `03-Angular-Projects/webtrans-angular` | Main web frontend (Angular 13) | ~56k (incl. `node_modules`) |
| `04-DevProjects` | .NET backend: Web host, Core API, Media API, Registration API | ~2.9k |
| `04-DevProjects-DLLs` | Vendored framework DLLs (`RafaiWFCore`, `RafaiWFOrm`, E-Way Bill, CsvHelper, …) | 21 |
| `05-SqlScripts` | All SQL: tables, procs, reports, migration, seeds | ~2.7k |
| `05-SqlScripts-Other` | Archived / one-time SQL | 22 |
| `SQL DEPLOYEMENT` | SQL deployment tooling (`dbking.cfg`, `.lst`, `.bat`, `.ps1`) | ~1.8k |
| `08-NG-Ionic-Project/WebTrans-App` | Newer mobile app (Angular 18 + Ionic/Capacitor) | ~2.5k |
| `06-POC-Projects` | POCs (`AiScanBenchmark`, `PocForRafaiWFOrm`, `WebtransMegaMenu`, `WebtransStub`) | 30 |
| `00-TerchnicalGuides` | PDFs/TXT guides on architecture, deployment, patterns | 9 |
| `01-Design-Tracking`, `02-UnitTesting` | Design aids, tracking sheets; SQL test scripts | — |
| `ACCOUNTPOSTING`, `090/091-SQL-Umbrella-*` | Accounting posting assets and SQL umbrella files | — |
| `docs/superpowers/{specs,plans}` | Design docs and implementation plans | — |

The repo is a **migration workspace**: a legacy ASP.NET/ASPX product is being migrated to
Angular + a .NET Core API + SQL Server, while remaining deployable alongside the old product
for existing customers. That dual-life is why the same database carries old and new objects.

---

## 2. Runtime architecture

```
Browser
  Angular 13 SPA (03-Angular-Projects/webtrans-angular)
        │  POST /api/UiFlowDispatcher/Main
        │  body = ApiInputWrap { ComponentId, FlowContext, DataInPackets, session }
        ▼
  LogisticsUI  (ASP.NET Core 6 host, Program.cs)
        │  project reference
        ▼
  LogisticsCoreApi  (class library)
        │  UiFlowDispatcherController
        │   └─ AppGlobalConfigData.UI_API_SERVICE_CACHE[ComponentId]
        │        └─ reflection → <X>DataService.invokeDataService()
        │             └─ switch (FlowContext) → <X>DataAccess static method
        │                  └─ raw ADO.NET (Microsoft.Data.SqlClient) and/or RafaiWFOrm
        ▼
  SQL Server  (WEBTRANS_* database; all logic in stored procedures)
```

Side services:

- **LogisticsCoreMediaApi** (`LogisticsCoreAseet`) — media/file viewer and attachments,
  ASP.NET Core, Swagger, session, static files.
- **WebTransRegistrationApi** — .NET 8 **minimal API**, separate modern codebase: resolves a
  client registration code to its service URL/logo/POD/version, app update checks, rate
  limiting, `ProblemDetails`, `IMemoryCache`, repository over `Sp_GetCompanyUrl`. This is the
  cleanest reference for "how a new service should look", as opposed to the legacy dispatcher.
- **External integrations** — E-Way Bill utility DLL, `ExternalAPI`/`jwfApiDataService`
  reflection endpoints, AI/vision scan (provider-swappable: Claude / OpenAI-compatible /
  Ollama), SMS/email.

There is **no dependency-injection container use for business services**. `UiFlowDispatcherController`
resolves the service class once into static caches by `ComponentId` and invokes it by
reflection. The `ComponentId → class name` list is hardcoded in
`LogisticsCoreApi/AppGlobalConfigData.cs`.

---

## 3. Frontend — `03-Angular-Projects/webtrans-angular`

### 3.1 Stack

| Concern | Choice |
|---|---|
| Framework | Angular **13.2**, NgModule-based (no standalone components) |
| Language | TypeScript, RxJS 7 |
| Grid | **AG Grid 27** (primary), jQuery **DataTables** (legacy), Kendo UI (vendored assets) |
| UI | Bootstrap 5, Angular Material 13, ng-select 8, Font Awesome / MDI |
| Charts | Chart.js 4 |
| Export/print | file-saver, html2canvas, custom print engine |
| PWA | `@angular/service-worker` + `ngsw-config.json` |
| Global scripts | **jQuery** loaded globally via `angular.json` `scripts[]` |
| State | No NgRx/state library; `localStorage` + service singletons |
| HTTP | Single central `RestApiService` (no HttpInterceptor) |
| Tests | Karma/Jasmine; mostly default `*.spec.ts`, a few real specs |

### 3.2 Folder layout

```
src/app/
  Auth/                 login + auth routing
  Components/           cross-cutting: error, Print, integrated, viewers, map
  domain/               all business screens (~693 .ts files)
    Master/ transactions/ reports/ dashboards/ AssetManagement/ Upload/ ...
    reports/            ~68 report components (gstrreport, tds-report, bank-reconciliation, ...)
  framework/
    core/               RestApiService, session, localstorage, utility, ORM wrapper, models
    dialogs/            modal + combo dialog services
    directives/         select / combo / UI-field directives
    guards/             AuthGuard, DomainGuard
  Menu/, index/, footerbar/, dashboardportlets/
  app.module.ts         one monolithic module (~836 lines)
  app-routing.module.ts
  domain/domain-routing.module.ts   (~3,825 lines — all routes hand-registered)
```

### 3.3 The request contract (most important convention)

Every screen calls:

```ts
oRestApiService.getPostApiResponse(
  sComponentId,        // e.g. 'LGT_TDS', 'LGT_REPORTS_ALL', 'LGT_TOOLS'
  sFlowContext,        // e.g. 'getTDSEntryPageData', 'saveTDSEntityGraph'
  oDataInPackets,      // plain object / dictionary
  lShowWaitDlg,
  oCallBack
);
```

`RestApiService` builds `ApiInputWrap`:

```json
{
  "ComponentId": "...",
  "FlowContext": "...",
  "DataInPackets": { ... },
  "CoreSessionData": { "LegacySessionId", "NewSessionId", "SecurityToken", "UniqueDataSubmitId" },
  "LogisticSessionData": { ... }
}
```

and POSTs to `api/UiFlowDispatcher/Main` (optionally prefixed by the
`MergedDotNetCoreVirtualPath` meta tag, for deployments under a virtual path). A parallel
`getPostApiMediaResponse` targets the media API.

Response is `ApiOutputWrap` with `Result`, `ErrorMsg`, `DataOutPackets`
(string→string, JSON-serialized payloads) and `oDataOutPackets` (object payloads). Callbacks
receive the whole wrapper; screens parse `DataOutPackets`.

### 3.4 Report framework (important for any new report/recon screen)

Grid reports are **metadata-driven from SQL**, not hardcoded:

- `s_report_config` — report id, title, logical SQL id, page-load method name.
- `s_report_column_config` — display columns, order, width, alignment, export flags.
- `s_logical_sql_config` — maps a logical name to the actual stored procedure/query.
- Generated report components typically hardcode two IDs:
  `LGT_REPORTS_ALL` (generic report service) or `LGT_TOOLS` (direct SP execution) plus the
  report name / procedure name.
- `GridReportApiContext` controls run-only vs run-and-export-CSV; `ReportsDataAccess`
  dispatches page-load methods (`getGstrNccReport`, `getTdsReportPageData`, …) through a
  static cache built at startup from report config.

Report page pattern (see `gstrreport.component.ts`, `tds-report.component.ts`):

1. `ngOnInit` → read `LegacySessionId` from query params, set default dates, load page data.
2. Page-load response supplies `ReportConfigMetaData`, dropdowns, app variables, session.
3. Build AG Grid `columnDefs` from config; optional summary strip.
4. Run report → `getCommonReportWrapperResult` → SP by logical SQL name → `aReportDataResult`.
5. Export CSV via the server wrapper (`RunReportAndExportCsv`) or client-side file-saver.

### 3.5 Other frontend conventions

- **`oGbThis`**: module-level `let oGbThis: any` assigned in `ngOnInit`/`ngAfterViewChecked`,
  used inside callbacks that lose `this` (combo dialog callbacks, DOM handlers). This is the
  established workaround and is used in nearly every screen.
- **Combo dialogs are DOM-subscribed**, not component-declared: `ComboDialogService.subscribeComboDialogs(...)`
  binds to elements carrying combo attributes; setup is driven by `ngAfterViewChecked` with a
  stage counter to avoid double init.
- **`lPageDataLoaded` promise** in HTML hides the page until page-load data arrives
  (see the E2E data-entry guide).
- **Enable/disable and summation logic** is written as central condition maps keyed by
  control id, not per-field handlers.
- **Session**: `LocalStorageService` holds `LegacySessionData`; `SessionManagementService`
  enforces a 60-minute idle timeout, throttles activity writes, and broadcasts session changes;
  login redirects through `AuthGuard`; `DomainGuard` checks domain/menu access.
- **Navigation to legacy**: `legacy-navigation.utils.ts` builds ASPX/legacy URLs and keeps
  `LegacySessionId` in the query string so old and new screens share a session.
- **Deployment/build**: `ng build --base-href="/migratedapp/angular/"`, output copied to the
  API `wwwroot`; `MergedDotNetCoreVirtualPath` meta tag is edited post-build per customer.
  (Deploy notes in `SQL DEPLOYEMENT/Deploy-Notes.txt`.)

### 3.6 Newer frontend (mobile / greenfield)

`08-NG-Ionic-Project/WebTrans-App` is the modern counter-example: Angular **18**, Ionic +
Capacitor, **lazy `loadChildren`/`loadComponent` routes** (`app.routes.ts`), `shared/`,
`components/`, `domain/{home,operations,crm,Masters,...}`. New greenfield work should follow
this style; work inside `webtrans-angular` must follow the NgModule/dispatcher style above.

---

## 4. Backend — `04-DevProjects`

### 4.1 Projects

| Project | Type | Target | Notes |
|---|---|---|---|
| `LogisticsUI` | ASP.NET Core web host | **net6.0** | `Program.cs`; CORS AllowAll; JSON keeps PascalCase; IIS max body; session; references Core |
| `LogisticsCoreApi` | Class library | **net6.0** | All controllers, data services, data access, models |
| `LogisticsCoreMediaApi/LogisticsCoreAseet` | Web API | net6.0 | Media/attachments, Swagger |
| `WebTransRegistrationApi` | Minimal API | **net8.0** | Modern reference implementation |

`LogisticsCoreApi.csproj` packages: `Microsoft.Data.SqlClient`, `Newtonsoft.Json`,
`EntityFramework 6.4.4` (legacy), `PDFsharp`/`PdfSharpCore`, `RestSharp`, plus vendored
`CsvHelper`, `RafaiWFCore`, `RafaiWFOrm`, `EwayBillUtility.Core`, `ExtendedApiLogger`,
`SSIM_TRACKING_API_INTEGRATION`, `System.Web.Http*`.

### 4.2 Layering

```
Controllers/UiFlowDispatcherController.cs     ← ONE generic entry point
AppGlobalConfigData.cs                        ← ComponentId → DataService registry (hardcoded)
DataServices/<Area>/<X>DataService.cs         ← extends BaseUiDataServicesHandler; switch on FlowContext
DataServices/<Area>/<X>DataAccess.cs          ← static methods; SQL/ORM; builds ApiOutputWrap
DataModel/RafaiWFOrm/<Area>/<X>DataModel.cs   ← POCO entity graphs (custom ORM)
DataModel/DotNetCoreOrm/...                   ← newer ORM models
DomainDesign/                                 ← session/domain helpers, constants
```

`DataServices` areas: `Ai`, `Auth`, `Contract`, `Dashboards`, `Domain`, `Email`, `Masters`,
`Printing`, `Reports`, `Tools`, `Transactions` (60+ transaction folders).

Typical `DataService`:

```csharp
public class XDataService : BaseUiDataServicesHandler {
  public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext) {
    var oOut = new ApiOutputWrap();
    try {
      switch (oPostData.FlowContext) {
        case "getXPageData":  oOut.DataOutPackets = XDataAccess.getPageData(...); break;
        case "getXEntityGraph": oOut = XDataAccess.getEntityGraph(...); break;
        case "saveXEntityGraph": oOut = XDataAccess.saveEntityGraph(...); break;
      }
    } catch (Exception ex) { oOut = ApiResult.Failed(ex, "Error in X handler", new()); }
    return oOut;
  }
}
```

Characteristic practices:

- **Flow-context dispatch** with string literals, not REST resources/verbs.
- **Static DataAccess classes**, sync calls, `Dictionary<string,string>` packets, JSON
  serialized inside packet values (often `Newtonsoft.Json`; some `System.Text.Json`).
- **Custom ORM** `RafaiWFOrm` (`RafaiWFOrmImplementation.getNewDataObject`, `DataState.DBAction`
  = Create/Update/Delete) plus **raw `SqlDataReader`** for reads. Entity graphs (header +
  details) are saved as one JSON "DataEntity".
- **`row_id` via DB sequences** (`rwf_sp_getNewRowId`, `seq_*`), not identity columns.
- **Session**: `CoreSessionData` (token/legacy session) + `LogisticSessionData`
  (user, company, branch, dept, rights) passed on every call; `keepSessionBehaviorAlive`
  touches the ASP.NET session; `AppGlobalConfigData.LogisticSessionData` static dictionary.
- **Logging**: `ApiLogService` / `ExtendedApiLogger` to `F:\log` (`ApiLogPath1`), request body
  logging in the dispatcher, file-based.
- **Errors**: exception caught per service, converted to `ApiResult.Failed`, `Result = 0/1`.
- **Component registry** is the feature switch: a new screen is invisible until a
  `Component` entry + `TBL_COMPONENT_MASTER` row + menu rights exist.
- **Reflection caches**: `UI_API_SERVICE_CACHE`, `INTEGRATION_API_SERVICE_CACHE`,
  `BULK_API_SERVICE_CACHE`, report page-load method cache.

### 4.3 Other controllers/endpoints

- `/api/UiFlowDispatcher/Main` — main UI API.
- `/api/jwfApiDataService/{actionName}` — reflection over `JwfDataServices` `[ActionName]`
  methods; falls back to `RequestExternolAPI`.
- `/api/ExternalAPI/{actionName}` — reflection over `ExternalAPI` for integrations.
- Media API serves uploaded/viewed files.

### 4.4 Configuration & security observations

- Connection strings and third-party keys are **local configuration only**. The real
  `appsettings.json` files are git-ignored; copy the committed `*.example.json` templates.
  Never commit real credentials; use environment variables/user-secrets and rotate any
  values that were previously committed.
- CORS is `AllowAnyOrigin/Method/Header` in the host; auth is session-token based, not JWT.
- Nullable enabled, but warnings suppressed (`8602`) and many `!` suppressions.

---

## 5. SQL — `05-SqlScripts` and the live DB

### 5.1 Scale (studied DB `WEBTRANS_NCCGROUPTEST`)

| Object | Count |
|---|---|
| Tables | 1,486 |
| Stored procedures | 3,608 |
| Views | 1,112 |
| Functions | 68 |
| Sequences | 196 |

### 5.2 Naming conventions (observed, not enforced)

**Tables**

| Pattern | Meaning | Count |
|---|---|---|
| `TBL_<DOMAIN>_<ENTITY>` | main tables (`TBL_CHALLEN_HEAD_SALES`, `TBL_GRN_DETAIL`, `TBL_TDS_MASTER`) | ~934 `TBL_` |
| `Vch*`, `Lr*`, `VMaster*` | legacy voucher/LR/vehicle tables | 34 / 25 / 17 |
| `tbl_*` | older lowercase tables | mixed |
| `<entity>2<target>` | FK-style reference column, e.g. `party2bus_cust`, `chal_createdby2branch`, `tds_master2tds_nature` | widespread |
| `*2app_elm`, `*2app_list` | reference to application list element / list (dropdowns) | widespread |
| `*_bfr<date>`, `*_bckup_*`, `*_test`, `*_delete`, `*_old` | **backup/scratch tables left in the DB** | dozens |

**Procedures** (mixed generations)

| Prefix | Meaning | Count |
|---|---|---|
| `lgt_` / `LGT_` | logistics (new/migrated) | 1,257 |
| `USP_` | user stored procedure (legacy) | 962 |
| `sp_` | legacy | 693 |
| `jwf_` | Rafai workflow framework | 176 |
| `rvpt_` | legacy reports | 64 |
| `Track_`, `PSP_` | tracking / payment service | 58 / 37 |

**Views**

`View*` (360), `vw_*` (349), `srchvw_*` (70, combo/search views), `inline*` (61),
`added_*` (49), `VO*` (40).

**Naming style inside objects**

- Snake_case columns (`challen_id`, `create_dt`, `partygstno`, `total_amount`) mixed with
  Pascal/camel (`createdDate`, `isFinal`, `IRNNo`) and abbreviations (`tds_per`, `schrg`,
  `hedu_cess`).
- Audit columns are **inconsistent across tables**: `create_date`/`modify_date` (132/26),
  `createdDate`/`updatedDate` (28/13), `createdIP`/`updatedIp`, `createdby_branch`.
  There is no universal soft-delete column; the frontend `NonDeletedRecordsFilter` filters
  ORM `DataState.DBAction = -1` in memory.
- Row identity is `row_id int` (often PK, sequence-generated) in ~1,880 columns; legacy
  tables sometimes use `vch_row_id`, `challen_id`, `bill_row_id`.

### 5.3 Script conventions

- **Idempotent DDL**: `IF NOT EXISTS (SELECT 1 FROM sys.tables ...) BEGIN CREATE TABLE ... END`.
- **Procedures**: `if exists(...) drop procedure ...; go` then `create procedure`, frequently
  with a sample call in a comment.
- **Report procs** use table variables as staging (`@aSalesData`, `@aBranches`), joins across
  masters, `@sFromDate varchar(10)`/`@sToDate`, and `dateadd(day,1,@sToDate)` exclusive upper
  bound. Branch filters arrive as a comma string and are split into a table.
- **Dynamic/utility** procs: `lgt_sp_AddColumnIfNotExists`, `rwf_sp_getPageDropdownLists`,
  `rwf_sp_getActiveReportConfiguration`, `rwf_sp_create_seq_for_table`.
- **Configuration data** is seeded through scripts: `s_report_config`,
  `s_report_column_config`, `s_logical_sql_config`, `TBL_COMPONENT_MASTER`, `TBL_APP_MENU`,
  `TBL_APP_LIST`/`TBL_APP_LIST_ELM`, `rwf_combo_dialogs_config`.

### 5.4 Deployment

- `SQL DEPLOYEMENT/dbking.cfg` points at the target DB; `SqlChanges.bat` runs a `.lst` list.
- Two lists: **baseline** (fresh DB) and **ongoing** (repeatable delta).
- New scripts are copied into a dated folder (e.g. `2025-06-june/SqlFiles`), added to the
  ongoing list, deployed, and `SqlChanges.log` is checked.
- `Deploy.ps1` categories: `TABLE`, `COMMON`, `PROC`, `INSERT`.
- `CREATE ONGOINGLIST/get-insert-files.ps1` regenerates the list from `03-Migration`.

### 5.5 Data-quality caveats relevant to any new module

- Backup/test tables and duplicate objects exist in the live schema; do not assume every
  `TBL_*` is authoritative.
- Master data can be sparse (`TBL_TDS_DETAIL` and `TBL_PARTY_TDSCAT` empty in UAT;
  `TBL_BUS_ACC.gstin` null; `TBL_STATEWISEUSERDATA` empty).
- Multiple GSTIN sources exist (`TBL_BUS_ACC`, `TBL_BUS_ACC_GST_DETAILS`,
  `TBL_STATEWISEUSERDATA`, `TBL_ADDRESS.gst_no`) with no single source of truth.

---

## 6. How a new feature is wired end-to-end (checklist)

This is the exact sequence the codebase implies. Use it for the reconciliation module.

1. **SQL tables + sequences**
   - Add idempotent `TBL_...` (or module-prefixed) scripts under `05-SqlScripts/03-Migration/`
     or `07-Table Scripts/`.
   - Add `seq_*` sequences if the module inserts rows through the ORM.
2. **Stored procedures / views**
   - Read/list/save procs, report grid procs; `lgt_sp_*` naming; report procs under
     `05-SqlScripts/05-Reports/GridReports`.
   - Add report metadata rows: `s_report_config`, `s_report_column_config`,
     `s_logical_sql_config`.
3. **Backend component**
   - `AppGlobalConfigData.cs`: `new Component { ComponentId = "LGT_...", ApiDataServiceClass = "LogisticsCoreApi.DataServices...." }`.
   - `DataServices/<Area>/<X>DataService.cs` : `BaseUiDataServicesHandler`, switch on
     `FlowContext`.
   - `DataServices/<Area>/<X>DataAccess.cs` : static methods, `ApiOutputWrap`, ADO/ORM.
   - `DataModel/RafaiWFOrm/<Area>/...` entity graph + `DataState`.
4. **Component master / menu / rights**
   - `TBL_COMPONENT_MASTER` row, `TBL_APP_MENU` (and menu head) row, role rights.
   - Combo/search configs in `rwf_combo_dialogs_config` if new pickers are needed.
5. **Angular screen**
   - New folder under `domain/reports` or `domain/transactions`.
   - Component + optional `.service.ts`; use `RestApiService` with the new `ComponentId`
     and flow contexts; AG Grid; combo dialogs; `lPageDataLoaded`; `oGbThis`.
   - Register in `app.module.ts` (declarations + imports if Material module needed),
     `domain-routing.module.ts`, and menu navigation; add legacy navigation if needed.
6. **Build & deploy**
   - `ng build --configuration production --base-href="/migratedapp/angular/"`.
   - `dotnet build LogisticsUI.sln`; deploy API to `Migratedapp`, Angular to `wwwroot`.
   - Add SQL to the ongoing `.lst`, deploy with `SqlChanges.bat`, verify the log.

---

## 7. Where GST/TDS reconciliation fits

| Layer | Recommended placement | Follows |
|---|---|---|
| SQL tables | `TBL_RECON_*` or `LGT_RECON_*` under `03-Migration/Reconciliation/` | `TBL_` + idempotent DDL + `seq_*` |
| SQL reports | `lgt_sp_recon_gst_grid`, `lgt_sp_recon_tds_grid` under `05-Reports/GridReports` | existing report SP style |
| Report metadata | `s_report_config`, `s_report_column_config`, `s_logical_sql_config` | generic report framework |
| Backend service | `DataServices/Reconciliation/ReconGstDataService`, `ReconTdsDataService` + DataAccess | flow-context switch |
| Component registry | `LGT_RECON_GST`, `LGT_RECON_TDS` in `AppGlobalConfigData` + `TBL_COMPONENT_MASTER` | registry pattern |
| File upload | reuse the existing attachment/media upload path; store raw portal file path + SHA-256 | existing `Upload`/media services |
| Angular | `domain/reconciliation/` with workbench + dashboard; register in module/routing/menu | AG Grid + RestApiService |
| Matching engine | SQL set-based procs for bulk auto-match, C# orchestration for rules/audit | `lgt_sp_*` + DataAccess |
| Audit | append-only table; write through DataAccess, never rely on client | existing audit idioms |

Notes:

- Do **not** add reconciliation columns to invoice/payment tables. Keep the module additive;
  derive status via joins, consistent with report-style reads.
- The existing GSTR report is a sales register, not a recon screen. Reuse its SP/join logic
  for the book-side extract, but build new procs for matching.
- TDS today lacks section/TAN/quarter/certificate metadata; the new module needs its own
  normalized tables and master-data cleanup rather than overloading `TBL_TDS_*`.
- Uploaded portal files must be retained (path + hash) for audit, matching the existing
  attachment model.

---

## 8. Strengths and risks (as found)

**Strengths**

- Clear, consistent dispatcher contract (`ComponentId` + `FlowContext`) end to end.
- Metadata-driven report framework keeps report screens thin.
- Set-based SQL and table-variable staging are used for reporting.
- Idempotent SQL scripts and a real ongoing-deployment process.
- A modern reference exists (`WebTransRegistrationApi`, Ionic app) for new services/screens.

**Risks / technical debt**

- Monolithic `app.module.ts` and a 3,825-line routing module; no lazy loading in the main app.
- Heavy reflection + hardcoded component registry; failures surface at runtime, not compile time.
- No HTTP interceptor, no central error/telemetry boundary; errors are per-call callbacks.
- Sync ADO calls, static caches, mixed Newtonsoft/System.Text.Json, duplicated DTOs.
- Inconsistent audit columns and no uniform soft-delete; `row_id` conventions vary.
- Live DB contains backup/test/duplicate tables and 3,600+ procs; object discovery is noisy.
- **Secrets and DB credentials were previously committed** in `appsettings.json`; the real
  files are now git-ignored and templates are committed instead. Rotate any values that
  remain in older history.
- Sparse/inconsistent GSTIN and TDS master data will undermine reconciliation until cleaned.
- Unit-test coverage is thin (default specs; `02-UnitTesting` is SQL scripts only).

---

## 9. Open questions for the team

1. Is the target the main `webtrans-angular` (NgModule/dispatcher) or the newer Ionic app for
   any part of reconciliation?
2. Who owns SQL deployment for the new module, and which `.lst`/folder cadence applies?
3. Is the component registry/menu still the required feature-flag mechanism, or is there a
   newer entitlement model?
4. Are we allowed to introduce a new .NET 8 service (like Registration API) for the import
   worker, or must everything live in `LogisticsCoreApi` (net6)?
5. Which environment is the source of truth for schema during development (UAT connection
   string vs a local/branch DB)?
6. Can existing committed credentials be rotated as part of this work?
