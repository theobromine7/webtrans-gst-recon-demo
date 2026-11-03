# Webtrans Vehicle Profitability

Native Angular 13 report in this project's `domain/reports` folder.

## Integration

- Route: `/App/VehicleProfitabilityReport`, registered with the existing `DomainGuard`, `componentName`, `route` and `SideBar` metadata.
- Declared once in `AppModule`, with conventional `.component.ts`, `.component.html` and `.component.css` files.
- Uses the existing `RestApiService.getPostApiResponse2` observable variant, allowing error handling and unsubscribe on navigation. This is the same shared service used by the callback-based `getPostApiResponse` wrapper; it supplies the configured URL and legacy/session envelope.
- Tools call: `LGT_TOOLS`, `executesp`.
- Packets: `ProcedureName: lgt_sp_vehicle_profitability_report`, `Parms: { FromDate, ToDate }`, `SendSessionData: True`.
- Tools resolves the active server-side session and injects `nLoginBranch` / `nLoginUser`. No hardcoded session, API URL or separate .NET endpoint is used.
- `nLoginBranch` remains in the Tools-compatible procedure signature but is intentionally not a SQL filter. The report returns company-vehicle trips across all branches for the selected date range.

## Stored procedure

Deploy `C:/Alim/POC/WebtransMigration1/05-SqlScripts/05-Reports/VehicleProfitability/lgt_sp_vehicle_profitability_report.sql` to the database already configured by the **Webtrans Tools API** (`RafaiWFOrmConfig.Main_MSSQL_Conn`).

The script defines a static, staged procedure. Report execution only reads operational tables and uses session-local temporary tables; it does not modify trips, revenue or expense records. Static column binding makes schema drift fail during deployment or execution instead of returning partial financial data.

Result contract:

1. `Result1`: `{ status, message, asOfUtc }`.
2. On `Ready`, `Result2`: vehicles; `Result3`: trips; `Result4`: financial source entries.
3. A missing required source column fails the procedure; the UI presents the Tools API error instead of showing partial financial results.

The component also rejects negative Tools results and malformed/incomplete response contracts. It never silently displays synthetic data for an API failure. A separately labelled sample preview is available for design review.

The procedure is deployed in `WEBTRANS_NG_CTS`, and `VehicleProfitabilityComponent` is registered for the Admin role with route `VehicleProfitabilityReport`. The inspected login-session procedure builds `ComponentList` from `TBL_COMPONENT_MASTER`, `TBL_COMPONENT_ROLE_MAPPING` and `TBL_USER_ROLE_MAPPING`. Refresh the login session after permission changes so the guard receives the updated component list.

## Report rules

- Own / Owned / Company vehicles only, across all branches. Vehicles without a master branch are labelled Unassigned.
- Closed trips by close date; open trips by creation date. Terminated trips excluded.
- Freight mode uses `@FRT` from LHS/DRS/FirstMile as a **provisional earnings proxy**, not verified customer sales. FirstMile-backed TempoSheet freight is suppressed.
- LR mode allocates each grand total equally across all unique linked trips before selecting the requested period, then summarizes those allocations per selected trip. Missing LR grand totals remain explicit. Never sum both revenue bases.
- Fuel, toll and trip expenses are separate source rows; cancelled, rejected and excluded entries are omitted. Pending/unmapped approvals remain included and flagged.
- Advances and balance settlements are not expenses. Possible generic fuel/toll overlap requires receipt review; matching amounts alone are not a safe duplicate key.
- Missing selected revenue or expense amounts block contribution. Zero revenue remains zero, without falling back to a different revenue source.
- Per-km and empty-running calculations preserve missing denominators. Live distance remains unavailable until actual trip-distance columns are verified.
- Full vehicle profit remains unavailable until maintenance, tyres, salary, insurance, permits, depreciation, interest and other ownership costs reconcile. Vehicles without trips remain listed, but zero trip cost does not imply zero ownership cost.
- Amounts assume a homogeneous source currency; no currency conversion or unsupported tax adjustment.

## Research

The supplied `TripClosing_DB_Tables.xlsx` table map and original Webtrans Trip Closing models/SQL establish the source relationships.
[Fleetio's operating cost report](https://help.fleetio.com/en_US/operating-cost-summary-report-5) informed vehicle drill-down, expense categories and cost per distance.
[Samsara's fleet cost guidance](https://www.samsara.com/guides/fleet-management-costs) informed the operational-driver approach.
The provisional revenue allocation and Webtrans source policies are specific implementation decisions, not vendor accounting rules.

## Checks

- `node qa/vehicle-profitability/test-models.cjs`: focused Jasmine financial and Tools-response tests using installed project dependencies.
- `powershell -File qa/vehicle-profitability/test-sql.ps1`: creates a uniquely named local fixture DB, installs the SP there, tests the Tools result contract, branch-independent date scope, financial rules and schema failures, then removes only that fixture DB.
- `ng build --configuration development --output-path dist/vehicle-profitability-check`: Angular 13 application/template compilation without overwriting the normal application build output.
- Full application `ngc -p tsconfig.app.json --noEmit` also verifies the module-declared template in its actual application scope.
