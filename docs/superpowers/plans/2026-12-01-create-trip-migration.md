# Create_Trip Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reproduce the legacy `Create_Trip.aspx` vehicle-Trip page as a new Angular feature (`domain/transactions/CreateTrip`) plus a new LogisticsCoreApi service (`LGT_CREATE_TRIP`), functionally identical to the ASPX, reusing all existing stored procedures.

**Architecture:** Mirror the TripClosing full-stack pattern (structure only): one `UiFlowDispatcher` component id `LGT_CREATE_TRIP` → `CreateTripDataService : BaseUiDataServicesHandler` switching on `FlowContext` → static `CreateTripDataAccess` methods that wrap existing SPs via `RafaiWFOrmImplementation` + `SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn)`. Angular `create-trip-list` + `create-trip-entry` follow the RWF E2E Data-Entry pattern; popup-lookup fields use `ComboDialogService`.

**Tech Stack:** .NET 6 (LogisticsCoreApi / LogisticsUI host), RafaiWFOrm, SQL Server (WEBTRANS_CAPERUAT), Angular (webtrans-angular), ag-grid, Telerik-free.

**Spec:** `docs/superpowers/specs/2026-11-24-create-trip-migration-design.md`

**Legacy source of truth:** `C:\Users\Adib\Downloads\Create_Trip.aspx` (markup, 2022 lines) and `Create_Trip.aspx.vb` (code-behind, 8123 lines). Line ranges below point to the exact method to copy field lists, SP parameters, and logic from. **Build target tree: `E:\Adeeb\WebtransMigration`** (SVN copy, where CAPERUAT is wired). The git tree (`E:\Adeeb\SvnRoot\WebtransMigration`) holds this plan/spec.

## Global Constraints

- Component id is exactly `LGT_CREATE_TRIP`; feature folder is `CreateTrip`.
- Reuse existing SPs verbatim — no new or altered procs. If a referenced SP is absent in CAPERUAT, surface the error; do not author it. Any unavoidable proc work is `CREATE OR ALTER` (never `ALTER`-only).
- POCO property CLR types must match their DB column types exactly — a mismatch makes `getSqlToObject` silently blank the row.
- ag-grid styling is shared: any grid CSS goes in `app.component.css` under `::ng-deep .ag-theme-custom`, never per-page.
- Never add filtered / indexed-view indexes to legacy `TBL_*` tables (ORM connection lacks `ARITHABORT ON`).
- All API data access goes through the dispatcher (`POST /api/UiFlowDispatcher/Main`) — no new controller.
- Faithful parity: every ASPX field and button is reproduced; no field, flow, or logic is imported from TripClosing/gdm.

## Review Focus

- **Save returns a non-empty `@errorout`/`@SuccessMsg`** (e.g. date-locked period, duplicate trip) — the entry page must surface the SP message verbatim and not persist, as the ASPX does (Task 6).
- **ORM blank-load from POCO type mismatch** — a trip whose row loads with a numeric/decimal column mapped to the wrong CLR type returns blank fields silently; load must be verified field-by-field against the ASPX for a real trip (Task 5).
- **Initiated-trip backlog lock / backdate rule** — when backlog count exceeds the app-var threshold, movement date and save are locked exactly as `ApplyInitiatedBacklogLock`/`ValidateTripBackdate` do (Task 7).
- **OUTSIDE VEHICLE / Service Type = Normal vendor handling** — selecting OUTSIDE VEHICLE reveals the manual-vendor field; Service Type Normal clears vendor; both must gate what is saved (Task 4, Task 6).
- **PTL trip type auto-copy** — choosing PTL copies origin city/region/warehouse into destination before save (Task 4).

---

## Task 1: API scaffold — POCOs, service, dispatcher registration

**Files:**
- Create: `04-DevProjects/LogisticsCoreApi/DataModel/RafaiWFOrm/Transactions/CreateTrip/TripHead.cs`
- Create: `.../CreateTrip/TripChargeDetail.cs`
- Create: `.../CreateTrip/TripDocketDetail.cs`
- Create: `.../CreateTrip/CreateTripEntity.cs`
- Create: `04-DevProjects/LogisticsCoreApi/DataServices/Transactions/CreateTrip/CreateTripDataService.cs`
- Create: `.../CreateTrip/CreateTripDataAccess.cs`
- Modify: `04-DevProjects/LogisticsCoreApi/AppGlobalConfigData.cs` (add component registration)

**Interfaces:**
- Produces: `CreateTripDataService.invokeDataService(ApiInputWrap, HttpContext) : ApiOutputWrap` (override). `CreateTripEntity { TripHead Head; List<TripChargeDetail> Charges; List<TripDocketDetail> Dockets; }`. POCO column sets mirror legacy `displaygdm_details` (head), `displaylhs_charges` (charge), and the `rglr_details` DataKeyNames + columns (docket). All later tasks consume these.
- Consumes: TripClosing pattern (`DataServices/Transactions/TripClosing/*`, `AppGlobalConfigData.cs` existing `LGT_*` lines).

- [ ] **Step 1: Define POCOs.** In `TripHead.cs`, declare properties for every persisted Entry-Main + Optional field from the spec §3.2–3.3, named and typed to match the `gdm_details` columns read in `Show_gdm_head` (`Create_Trip.aspx.vb:4367-4790`, which reads `dt.Rows(0)("...")`). `TripChargeDetail.cs` mirrors the charge grid hidden fields (`_row_count`, `_row_id_status`, `_row_id`, `_row_charge_code`, `pr_lhs_chrg_hd2chrg_hd`, `pr_amount`) from `Load_lhs_charges` (`:703-829`). `TripDocketDetail.cs` mirrors `rglr_details` columns (aspx `:1094-1140`). Types must match DB columns (Global Constraints).
- [ ] **Step 2: Build the service shell.** Copy `TripClosingDataService.cs` structure into `CreateTripDataService.cs`; `switch(oPostData.FlowContext)` with the full case list from spec §4.1, each delegating to a `CreateTripDataAccess` method. Stub every `CreateTripDataAccess` method to `return new ApiOutputWrap()` / empty dictionary for now.
- [ ] **Step 3: Register the component.** In `AppGlobalConfigData.cs`, add `new Component() { ComponentId = "LGT_CREATE_TRIP", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.CreateTrip.CreateTripDataService", Active = true },` next to the other `LGT_*` registrations.
- [ ] **Step 4: Build.** Run: `dotnet build 04-DevProjects/LogisticsCoreApi/LogisticsCoreApi.csproj -c Debug`. Expected: build succeeds, no errors.
- [ ] **Step 5: Verify registration loads.** Run the LogisticsUI host (`dotnet run --project 04-DevProjects/LogisticsUI`) and POST `{ "ComponentId": "LGT_CREATE_TRIP", "FlowContext": "noop" }` to `/api/UiFlowDispatcher/Main`. Expected: HTTP 200 with an empty `ApiOutputWrap` (no "component not found" / key exception).
- [ ] **Step 6: Commit.** `git add` the new files + `AppGlobalConfigData.cs`; commit `feat(api): scaffold CreateTrip data service + POCOs + LGT_CREATE_TRIP registration`.

## Task 2: View list (FlowContext `getViewList`)

**Files:**
- Modify: `.../CreateTrip/CreateTripDataAccess.cs` (implement `getViewList`)
- Create: Angular `03-Angular-Projects/webtrans-angular/src/app/domain/transactions/CreateTrip/create-trip-list/create-trip-list.component.{ts,html,css,spec.ts}`
- Modify: transactions routing module (add `CreateTrip` route) + `app.module.ts` declarations if not standalone — follow how TripClosing is wired.

**Interfaces:**
- Produces: `CreateTripDataAccess.getViewList(Dictionary<string,string> filters, CoreSessionData) : ApiOutputWrap` where `filters` carries segment, originBranch, destBranch, status, searchText, openClosed. Returns the `SP_TRIP_List` rows as the grid rows (columns per spec §3.1).
- Consumes: Task 1 service switch.

- [ ] **Step 1: Implement `getViewList`.** Port the filter + SP call from `GETDATA`/`Shared_GETDATA`/`rgcustom_NeedDataSource` (`:4144-4278`, `:4008-4085`, `:3985-4007`; SP `SP_TRIP_List` at `:4021`). Return rows via `RafaiWFOrmImplementation.getSqlToObject` or a `DataTable`→dictionary projection matching the existing list pattern in TripClosing's list access.
- [ ] **Step 2: Build the list component.** Mirror `trip-closing-list` structure: search filter controls for the four multi-selects + search text + Open/Closed toggle + Show button; ag-grid with the spec §3.1 columns; Select emits the chosen `row_id` and routes to the entry component. Grid CSS in `app.component.css` only.
- [ ] **Step 3: Wire routing.** Add the `CreateTrip` route mirroring the TripClosing route entry.
- [ ] **Step 4: Verify against DB.** `ng serve`; open the list; run a search with real filters and confirm rows/columns match the ASPX for the same filters (compare a handful of trip numbers).
- [ ] **Step 5: Commit.** `feat(create-trip): view list — getViewList flow + list component + route`.

## Task 3: Entry page load + static combos + lookup (popup) flows

**Files:**
- Modify: `CreateTripDataAccess.cs` (`getEntryPageData`, `getCity`, `getWarehouse`, `getDriver`, `getVehicle`, `getVehicleAgent`, `getSegments`)
- Create: Angular `.../CreateTrip/create-trip-entry/create-trip-entry.component.{ts,html,css,spec.ts}`

**Interfaces:**
- Produces: `getEntryPageData(Dictionary<string,string>, CoreSessionData) : Dictionary<string,string>` returning an empty `CreateTripEntity` + static combo lists (trip type, transport mode, service type, vehicle type, status, segments). Lookup flows each take the combo-dialog search payload and return rows: `getCity` (GetCITY `:1273-1347`), `getWarehouse` (`:1348-1403`), `getDriver` (`:1471-1535`), `getVehicle` (`:509-591`), `getVehicleAgent` (`:378-432`; SP `SP_Vehicle_AgentDetails`), `getSegments` (`USP_CREATE_TRIP_GET_SEGMENTS` `:5303-5375`).
- Consumes: Task 1 POCOs/service.

- [ ] **Step 1: Implement static combo binds.** Port `Bind_status` (`:5254`), trip-type/transport-mode/service-type/vehicle-type/mode-of-pay binds from `Page_Load` (`:36-293`) and `BindSegment` (`:5303`). Return as combo option lists in `getEntryPageData`.
- [ ] **Step 2: Implement the six lookup flows** from the referenced web-method bodies, each returning the same columns the ASPX combo/combogrid showed (city/pincode/region/branch/state; warehouse; driver; vehicle multi-col; vendor; segment).
- [ ] **Step 3: Build the entry form shell.** Reproduce every Entry-Main + Optional field (spec §3.2–3.3) with the correct control type; popup fields use `ComboDialogService` + `SearchDataSpec`/`SearchDataMode` bound to the Task-3 lookup flows; static combos bind to Step-1 lists. Promise-gate the render per the RWF E2E pattern (Section 1).
- [ ] **Step 4: Port client-side calcs & field interactions** (spec §3.4) into the component: distance = max(0, EndKm−StartKm); rate-per-kg/km from BALANCE charge; OUTSIDE VEHICLE manual-vendor toggle; Service Type Normal clears vendor; PTL auto-copy origin→destination. Drive view refresh via `ngDoCheck` (Section 3) and enable/disable via the conditions-map processor (Section 6).
- [ ] **Step 5: Verify.** `ng serve`; open a blank entry; confirm all fields/buttons present, each popup opens its grid and sets the field, static combos populate, and the calcs fire on input.
- [ ] **Step 6: Commit.** `feat(create-trip): entry load — page data, combos, lookup dialogs, client calcs`.

## Task 4: Entry — load existing trip (FlowContext `getEntityGraph`)

**Files:**
- Modify: `CreateTripDataAccess.cs` (`getEntityGraph`)
- Modify: `create-trip-entry.component.ts` (bind loaded entity)

**Interfaces:**
- Produces: `getEntityGraph(string entityRowId, CoreSessionData) : ApiOutputWrap` returning a populated `CreateTripEntity` (head + charges + dockets) loaded via `USP_GET_TRIP_RECORD`.
- Consumes: Task 1 POCOs; Task 3 entry form.

- [ ] **Step 1: Implement `getEntityGraph`.** Port `Show_gdm_head` (`:4367-4790`; SP `USP_GET_TRIP_RECORD` `:4445`) and `SetTripData` (`:4349-4366`): read the DataSet tables into `TripHead` + `List<TripChargeDetail>` + `List<TripDocketDetail>`. Map every field the ASPX maps.
- [ ] **Step 2: Bind on load.** When the list Select routes with a `row_id`, call `getEntityGraph` and populate every control, the charges grid, and the LR grid; apply the same enable/disable as the ASPX on an existing record (`DISABLEFIELDS` `:5000`).
- [ ] **Step 3: Verify field-by-field.** Load a real existing trip; compare every field value against the same trip in the ASPX page. Confirm no field is blank where the ASPX shows a value (ORM type-mismatch check — Review Focus).
- [ ] **Step 4: Commit.** `feat(create-trip): load existing trip via getEntityGraph`.

## Task 5: Charges — apply contract, GST, distance

**Files:**
- Modify: `CreateTripDataAccess.cs` (`applyContractCharges`, `calcGst`, `calcDistance`, `saveDistance`)
- Modify: `create-trip-entry.component.ts` (charges grid interactions, Apply Contract)

**Interfaces:**
- Produces: `applyContractCharges(payload, CoreSessionData) : ApiOutputWrap` (charge list), `calcGst(payload) : ApiOutputWrap`, `calcDistance(fromPin, toPin) : ApiOutputWrap`, `saveDistance(fromPin, toPin, distance) : ApiOutputWrap`.
- Consumes: Task 4 entity (charges list).

- [ ] **Step 1: Implement contract charge application.** Port `GetApplycontract` (`:7825-7921`), `ApplyCntrCharges_lhs` (`:5738-6790`), `ApplyChargesLrWise` (`:6791-7824`), `Load_lhs_charges` (`:703-829`; SP `SP_ChargeDetails`). Return the computed charge rows.
- [ ] **Step 2: Implement GST + distance.** Port `CalculateGST_New`/`Get_USP_GET_GST_PER_FOR_MOMENT` (`:5091-5253`), `GETDISTANCE` (`:4114-4143`; `sp_GetPincodeDistance`), `SaveDistance` (`:5633-5727`; `sp_InsertPincodeDistance`).
- [ ] **Step 3: Wire the charges grid + Apply Contract** in the entry component: editable Amount recomputes GST and the rate fields; Apply Contract calls `applyContractCharges` and refills the grid; distance calc/save as ASPX.
- [ ] **Step 4: Verify.** Load/enter a trip with a contract; click Apply Contract; confirm charge rows, GST, and rate/distance values match the ASPX to the same precision.
- [ ] **Step 5: Commit.** `feat(create-trip): charges — apply contract, GST, distance`.

## Task 6: Save (FlowContext `saveEntityGraph`) + guards

**Files:**
- Modify: `CreateTripDataAccess.cs` (`saveEntityGraph`)
- Modify: `create-trip-entry.component.ts` (Save/Cancel actions, message surfacing)

**Interfaces:**
- Produces: `saveEntityGraph(CreateTripEntity, LogisticSessionData) : ApiOutputWrap` returning the SP's `@SuccessMsg` / `@errorout` and the saved `row_id`/trip no.
- Consumes: Tasks 1,3,4,5 (entity + charges).

- [ ] **Step 1: Implement save.** Port `cmdSave_Click` (`:1931-2908`): build the full `USP_SAVEGDMLHS_TRIP` parameter set (`:2747` + output `@SuccessMsg`/`@errorout`) exactly from the VB, including charge-list and docket marshaling, OUTSIDE VEHICLE/manual-vendor and Service-Type-Normal handling, and PTL auto-copy already applied client-side. Return the output params.
- [ ] **Step 2: Enforce save guards.** Port transaction date-lock (`USP_TRANSACTION_LOCK` `:1536-1577`) and `ValidateTripBackdate` (`:1915-1926`) checks before the SP call; on block, return the message without saving.
- [ ] **Step 3: Wire Save/Cancel.** Save calls `saveEntityGraph`, surfaces `@errorout`/`@SuccessMsg` verbatim (red for error), and does not clear on error; Cancel confirms then clears (`Button1_Click` `:2909-2944`, `ClearFormFields` `:2958`).
- [ ] **Step 4: Verify.** Enter a valid trip and Save → row persists and success message matches ASPX; enter a date-locked/duplicate case → same block message, no persist (Review Focus).
- [ ] **Step 5: Commit.** `feat(create-trip): save via USP_SAVEGDMLHS_TRIP + date-lock/backdate guards`.

## Task 7: Docket link, backlog lock, RFQ, approval, new-vehicle, Optional tab

**Files:**
- Modify: `CreateTripDataAccess.cs` (`linkDockets`, `getLinkableDockets`, `checkLrTripStatus`, `rfqOperation`, `submitApproval`, `saveVehicleMaster`, backlog helpers)
- Modify: `create-trip-entry.component.ts` (docket add/link UI, RFQ, Submit-for-Approval, new-vehicle quick-add, Optional tab + file upload)

**Interfaces:**
- Produces: `linkDockets`, `getLinkableDockets`, `checkLrTripStatus`, `rfqOperation`, `submitApproval`, `saveVehicleMaster`, `getInitiatedBacklog` — each `(payload, session) : ApiOutputWrap`.
- Consumes: Tasks 3,4,6.

- [ ] **Step 1: Docket link.** Port `prepare_LRdetails_main` (`:3722-3974`; `SP_LRHeadWithDetails_For_GDM_TO_EDIT/_ADD(_SME)`), `added_cmdLinklrs_Click` (`:914-1058`), `GetOpenTripForLrMessage`/`USP_CHECK_LR_TRIP_STATUS` (`:1059-1098`); wire the add/link listbox + LR grid + Delete.
- [ ] **Step 2: Backlog lock.** Port `GetInitiatedTripBacklogCount*` (`:1631-1736`), `ApplyInitiatedBacklogLock` (`:1750-1774`), `GetTripBackdateAllowedDays` (`:1897`; `USP_GET_APP_VARIABLE`); lock movement date/save when over threshold and show the backlog message (Review Focus).
- [ ] **Step 3: RFQ + approval.** Port `btnSubmitApproval_Click` (`:5376-5418`), `Send_Mail`/`Get_MailData` (`:5419-5546`; reuse existing `DataServices/Email`), and RFQ (`USP_RFQ_Operation` `:5468`; RFQ button navigates to the migrated New_RFQ target).
- [ ] **Step 4: New-vehicle quick-add + Optional tab.** Port `cmdAddNewVehicle_Click`/`Before_Save_of_vehicle_master` (`:592-698`; `SP_SAVE_NEW_VEHICLE`); build the Optional tab fields (Transporter AWB, Expected TAT Date, STN No, InvRec Dt, E-way No/Date/Expiry, Contract Id) and file upload via the existing upload endpoint.
- [ ] **Step 5: Verify.** Link a docket; trigger the backlog lock with a qualifying case; submit for approval (mail sent); quick-add a vehicle; save with Optional-tab values populated — each matches ASPX behavior.
- [ ] **Step 6: Commit.** `feat(create-trip): dockets, backlog lock, RFQ, approval, new-vehicle, optional tab`.

## Self-review notes
- Spec coverage: list (T2), entry load/combos/popups/calcs (T3), existing-trip load (T4), charges/GST/distance (T5), save+guards (T6), dockets/backlog/RFQ/approval/vehicle/optional (T7), scaffold+registration (T1) — all spec §3–4 sections mapped.
- Review-Focus items each land in a task's verify step (save message T6, blank-load T4, backlog T7, OUTSIDE VEHICLE/Normal T4+T6, PTL T4).
- Verification is build + run-against-CAPERUAT + ASPX parity, per project convention (no fabricated unit tests).
