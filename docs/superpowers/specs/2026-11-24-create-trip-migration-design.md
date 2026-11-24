# Create_Trip → Angular + API Migration — Design Spec

**Date:** 2026-11-24
**Author:** Alim Rafai (with Claude)
**Status:** Draft for review

## 1. Purpose & intent

Migrate the legacy `Create_Trip.aspx` / `Create_Trip.aspx.vb` (vehicle **Trip** creation — the
`USP_SAVEGDMLHS_TRIP` flow) to:

- a new **Angular** feature `domain/transactions/CreateTrip/` (list + entry), and
- a new **LogisticsCoreApi** service `DataServices/Transactions/CreateTrip/`,

so that the new page is **functionally identical** to the ASPX page.

### Agreed constraints (from the user)
1. **All fields and buttons** present on the ASPX page are reproduced on the Angular page.
2. Fields that in the ASPX used a **popup / lookup** (Telerik `RadComboBox` with
   `WebServiceSettings`, or jQuery `combogrid`) become Angular **combo-dialog** controls
   (`ComboDialogService` + `SearchDataSpec`/`SearchDataMode`): open popup grid → select a record → value set.
3. **Functional parity with the ASPX is the bar.** From the reference page (TripClosing) we take
   **only the coding structure and pattern** — none of its fields, flows, or business logic.
4. **Reuse the existing legacy stored procedures** as-is (no new/altered procs), exactly as
   TripClosing wraps existing SPs.

### Build target
- Code is built in **`E:\Adeeb\WebtransMigration`** (the SVN working copy), where the active DB
  connection in `04-DevProjects/LogisticsUI/appsettings.json` is
  `WEBTRANS_CAPERUAT @ 178.63.40.241,61958` (verified — matches the credentials provided).
- This spec lives in the git repo (`E:\Adeeb\SvnRoot\WebtransMigration\docs\...`).
- Component id: **`LGT_CREATE_TRIP`**.

## 2. Reference pattern (from TripClosing — structure only)

**API**
- `UiFlowDispatcherController` → single endpoint `POST /api/UiFlowDispatcher/Main` taking
  `ApiInputWrap { ComponentId, FlowContext, DataInPackets, CoreSessionData, LogisticSessionData }`,
  routed by `ComponentId` to the registered `UiApiService`.
- `XxxDataService : BaseUiDataServicesHandler` overrides `invokeDataService(ApiInputWrap, HttpContext)`,
  `switch (oPostData.FlowContext)` → static `XxxDataAccess` methods; returns `ApiOutputWrap`.
- `XxxDataAccess` uses `RafaiWFOrmImplementation.getNewDataObject(typeof(Poco))`,
  `getSqlToObject(typeof(Poco), props, reader)`, and `SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn)`
  with `CommandType.StoredProcedure`. Multi-resultset SP → entity graph (head + detail lists).
- Components registered in `AppGlobalConfigData.cs` as
  `new Component() { ComponentId = "...", ApiDataServiceClass = "...", Active = true }`.
- POCOs under `DataModel/RafaiWFOrm/Transactions/<Feature>/`.

**Angular**
- `domain/transactions/<Feature>/<feature>-list` + `<feature>-entry` components.
- RWF E2E Data-Entry pattern (per `00-TerchnicalGuides/RWF-Full-E2E-Data-Entry-Pattern.txt`):
  Promise-gated render on highest div; Section 1 page-load/init + combo subscribe/callbacks;
  Section 2 combo callbacks + central form-change; Section 3 `ngDoCheck` for view refresh
  (charge summations); Section 4 UI event handlers (clicks); Section 5 central `invokeDataService`;
  Section 6 client-side business logic (conditions map + central processor for enable/disable).
- Imports as in `gdmentry`/TripClosing: `RestApiService`, `RafaiOrmWrapper`, `ComboDialogService`,
  `SearchDataSpec`/`SearchDataMode`, `ManageClientData`, `LocalStorageService`, `UtilityService`,
  `ObjectReference`, `LogisticSessionData`, `ControlType`, `EnableDisableEntry`.

## 3. Legacy source map (what we reproduce)

### 3.1 Tabs / layout
- **Tab 1 — Open/Closed List** (`rgcustom`): search filters = Business Segment (multi), Origin Branch
  (multi), Destination Branch (multi), Trip Status (multi), Search text (Trip No / Docket No),
  Open/Closed radio, **Show**. Grid columns: Select, Trip No (`Gdm_id`), Docket No (`lr_ids`),
  Reference Docket No, Date, **Update Arrival** (link → LAR), Origin Branch, Destination Branch,
  Total Weight, Vehicle No, Vendor, Trip Status, L1/L2 Approved By/Date, L1 Return Reason/By/Date,
  Rfq Id, Rfq Status.
- **Tab 2 — Entry**, with sub-tabs **Entry Main** and **Optional**.

### 3.2 Entry Main — fields (faithful list)
Trip Type (combo), Transport Mode (combo), Trip No (`txtdoc_no`, read-only/auto), Movement Date
(`txtcreate_dt`, date), Origin Pincode→City **[popup]**, Origin Region (combo, disabled/auto),
Origin Branch/Warehouse **[popup]**, Trip Status (read-only), Destination Pincode→City **[popup]**,
Destination Region (combo, auto), Destination Branch/Warehouse **[popup]**, Google Distance (Km),
Service Type (combo), Vehicle No **[popup/combogrid]** + quick-add (new vehicle), Vendor **[popup]**
+ manual vendor textbox (shown when "OUTSIDE VEHICLE"), Vehicle Type (combo), Driver Name,
Driver No, Vendor Weight, Vendor Docket No, Start KM, End KM, Rate Per KG Trip Wt (read-only),
Rate pr KM (read-only), Docket Number add/link (listbox + link LRs), Remarks, Trip Weight (auto),
Trip Qty (auto), Rate Per Kg Vendor Wt (read-only), Distance (Km), Rfq Id (read-only),
Rfq Status (read-only), Segment (combo), Vehicle Nature (hidden/auto).

**Charges grid** (`gvlhs_charges`): Title, Amount (editable, triggers GST/rate recalc), hidden
(row_count, status, row_id, charge_code). **Apply Contract** link. Cal TDS (hidden), Clear (hidden).

**LR details grid** (`rglr_details`): Docket No, LR Date, Reference Docket No, Consignor, Consignee,
Destination Pincode, Distance, Item Description, Make, Model, Serial No, Weight, Qty, Invoice No,
From/To State, From/To City, Delete.

**Action buttons:** RFQ, Submit For Approve, Save, Cancel (+ hidden Print, Contr).

### 3.3 Optional tab — fields
Transporter AWB, Expected TAT Date, STN No., InvRec Dt, E-way Bill No, E-Way Bill Date,
E-Way Expiry Date, Contract Id, File Upload (iframe). (Hidden legacy payment block — Loader,
Cheque Amount/No/Date/Bank, Bank Chrg Amt, Mode Of Pay — reproduced only if currently used;
flagged for confirmation, see Open Questions.)

### 3.4 Client-side calcs (reproduced in Angular)
- `calculateDistance()` → Distance = max(0, EndKm − StartKm).
- Rate Per Kg (Trip Wt) = BALANCE charge / Trip Weight; Rate Per Kg LR = BALANCE / Trip Weight;
  Rate Per Kg Vendor Wt = BALANCE / Vendor Weight (3 dp); Rate pr KM = BALANCE / Distance.
- `calculateBothRates()` recomputes all on charge-amount / weight / distance change (Section 3 ngDoCheck).
- OUTSIDE VEHICLE → show manual vendor textbox; Service Type = Normal → clear vendor.
- PTL trip type → auto-copy origin city/region/warehouse to destination.

### 3.5 Stored procedures reused (verbatim, no changes)
| Purpose | SP |
|---|---|
| Save trip (head+lhs+charges) | `USP_SAVEGDMLHS_TRIP` (ExecuteNonQuery, output `@SuccessMsg`,`@errorout`) |
| Load existing trip | `USP_GET_TRIP_RECORD` (DataSet: head + child tables) |
| View list | `SP_TRIP_List` (+ legacy `GETDATA`/`Shared_GETDATA` filter logic) |
| City/pincode lookup | `GetCITY` source SP (combo) |
| Warehouse lookup | `GetWarehouse` source SP |
| Driver lookup | `GetDriverTelerik` source SP |
| Vehicle lookup | `GetVehicle` / `SP_Vehicle_MASTER_EFFECTIVEDATEWISE` |
| Vehicle agent/vendor | `SP_Vehicle_AgentDetails` / `GetVehicleAgent1` |
| Segments | `USP_CREATE_TRIP_GET_SEGMENTS` |
| Distance get/insert | `sp_GetPincodeDistance` / `sp_InsertPincodeDistance` |
| Charges on contract apply | `SP_ChargeDetails` + `GetApplycontract` logic (`ApplyCntrCharges_lhs`/`ApplyChargesLrWise`) |
| GST per moment | `USP_GET_GST_PER_FOR_MOMENT` |
| Link/add dockets | `SP_LRHeadWithDetails_For_GDM_TO_ADD(_SME)` / `_TO_EDIT`, `USP_CHECK_LR_TRIP_STATUS` |
| New vehicle master | `SP_SAVE_NEW_VEHICLE` |
| RFQ | `USP_RFQ_Operation` |
| Approval mail data | `Get_MailData` + existing Email data service |
| Transaction lock / backlog | `USP_TRANSACTION_LOCK`, `SP_TRIP_INITIATED_BACKLOG_COUNT`, `USP_GET_APP_VARIABLE` |

## 4. Target design

### 4.1 API — `LogisticsCoreApi/DataServices/Transactions/CreateTrip/`
- **`CreateTripDataService.cs`** : `BaseUiDataServicesHandler`; `switch(FlowContext)`:
  - `getEntryPageData` — bind static combos (trip type, transport mode, service type, vehicle type,
    status, segments, mode-of-pay, bank) + empty `CreateTripEntity`.
  - `getViewList` — `SP_TRIP_List` with filters (segment/origin/dest/status/search/open-closed).
  - `getEntityGraph` — load existing trip via `USP_GET_TRIP_RECORD`.
  - `saveEntityGraph` — build params from `CreateTripEntity`, call `USP_SAVEGDMLHS_TRIP`,
    return `@SuccessMsg`/`@errorout`.
  - Lookup flows for combo-dialogs: `getCity`, `getWarehouse`, `getDriver`, `getVehicle`,
    `getVehicleAgent`, `getSegments`.
  - `applyContractCharges`, `calcGst`, `calcDistance`, `saveDistance`.
  - `linkDockets`, `getLinkableDockets`, `checkLrTripStatus`.
  - `rfqOperation`, `submitApproval`, `saveVehicleMaster`.
- **`CreateTripDataAccess.cs`** — static methods; ORM + SP calls per §3.5; multi-resultset load into
  `CreateTripEntity`.
- **POCOs** — `DataModel/RafaiWFOrm/Transactions/CreateTrip/`: `TripHead` (gdm_details columns),
  `TripChargeDetail` (lhs_charges), `TripDocketDetail` (linked LR), plus `CreateTripEntity`
  (head + `List<TripChargeDetail>` + `List<TripDocketDetail>` + optional lists).
  POCO property types must match DB column types (per ORM blank-load gotcha).
- **Registration** — add to `AppGlobalConfigData.cs`:
  `new Component() { ComponentId = "LGT_CREATE_TRIP", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.CreateTrip.CreateTripDataService", Active = true }`.

### 4.2 Angular — `domain/transactions/CreateTrip/`
- `create-trip-list/` (component .ts/.html/.css/.spec) — search filters + results grid (ag-grid,
  shared theme), Select → open entry; Open/Closed toggle.
- `create-trip-entry/` — full entry form per §3.2–3.4: Entry Main + Optional sub-tabs, charges grid,
  LR grid, combo-dialogs for popup fields, client-side calcs via ngDoCheck, enable/disable matrix,
  RFQ / Submit-Approve / Save / Cancel actions. Component id `LGT_CREATE_TRIP`.
- Routing entry added to the transactions routing module. Grid CSS stays in shared
  `app.component.css` (`::ng-deep .ag-theme-custom`), not per-page.

## 5. Implementation order (single plan, testable phases)
1. API scaffold: POCOs + `CreateTripEntity`, `CreateTripDataService`, `CreateTripDataAccess` stub,
   `AppGlobalConfigData` registration; build passes.
2. View list: `getViewList` + `create-trip-list` Angular.
3. Entry load + combos: `getEntryPageData`, `getEntityGraph`, lookup flows; `create-trip-entry`
   form render + combo-dialogs; client-side calcs.
4. Save: `saveEntityGraph` → `USP_SAVEGDMLHS_TRIP`; validations, date-lock/backlog guards.
5. Charges + contract + GST + distance: apply-contract, GST recalc, distance get/save.
6. Docket link, RFQ, Submit-for-Approval (+ mail), new-vehicle quick-add, Optional tab (e-way/AWB/TAT),
   file upload.

## 6. Acceptance
- List search returns same rows/columns as ASPX for the same filters.
- Load existing trip populates every field matching ASPX.
- Save produces the same `USP_SAVEGDMLHS_TRIP` result (success + persisted row) as ASPX for
  equivalent input; errors surfaced identically.
- Charges/GST/rate/distance calculations match ASPX to the same precision.
- RFQ, approval, docket-link, new-vehicle behave as ASPX.

## 7. Open questions / assumptions
1. **Hidden legacy blocks** (`dvunused` payment: cheque/bank/mode-of-pay; Loader; `cmdLoading` Print;
   `cmdcntrapply`) are `display:none` in ASPX. Assumption: **omit** unless you confirm they're live.
2. **"Update Arrival"** link and **RFQ** navigate to already-migrated Angular targets (LAR / New_RFQ)
   — wire routes, do not re-migrate those pages.
3. **File upload** uses the existing upload mechanism/endpoint used by other migrated pages.
4. **Email on approval** uses the existing `DataServices/Email` service.
5. SPs exist and are unchanged in CAPERUAT; if any is missing we surface it rather than author it
   (per the ALTER-only-SP deployment gotcha, any proc work would be `CREATE OR ALTER`).
6. Menu/permission entries for the new route are added by you.
