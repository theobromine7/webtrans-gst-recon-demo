# Running WebtransMigration from a clean machine

This branch (`gst-reconciliation`) was verified from a fresh clone: backend
build, Angular install/build, and the GST reconciliation page-data flow all
worked.

## 1. Prerequisites

| Requirement | Notes |
| --- | --- |
| .NET 6 SDK | The solution targets `net6.0`. |
| Node.js + npm | Angular 13.2. `npm ci` was verified from the committed lockfile. |
| SQL Server access | Set the host in your local `appsettings.json` (copy the committed example). The machine must be able to reach it. |
| SQL logins | Set the main and reconciliation database credentials in your local `appsettings.json`; they are never committed. |
| Git | To clone the branch. |

The native DLLs used by the API are committed under `04-DevProjects-DLLs`.
No external `EWAYBILLUTILITYProjects` checkout is required.

## 2. Clone and switch to the branch

```powershell
git clone https://github.com/Rafai-Technologies/WebtransMigration.git
cd WebtransMigration
git checkout gst-reconciliation
```

### Local settings (required before building)

The real `appsettings.json` files are git-ignored. Copy the committed
templates and fill in your local database and API values:

```powershell
Copy-Item 04-DevProjects/LogisticsUI/appsettings.example.json 04-DevProjects/LogisticsUI/appsettings.json
Copy-Item 04-DevProjects/LogisticsCoreMediaApi/LogisticsCoreAseet/appsettings.example.json 04-DevProjects/LogisticsCoreMediaApi/LogisticsCoreAseet/appsettings.json
Copy-Item 04-DevProjects/WebTransRegistrationApi/src/WebTransRegistrationApi/appsettings.Example.json 04-DevProjects/WebTransRegistrationApi/src/WebTransRegistrationApi/appsettings.json
```

Never commit real connection strings, passwords or API keys.

## 3. Build and run the API

```powershell
dotnet build 04-DevProjects/LogisticsUI/LogisticsUI.sln

dotnet run --project 04-DevProjects/LogisticsUI/LogisticsUI.csproj `
  --urls "http://localhost:5633"
```

The API listens on `http://localhost:5633`.

## 4. Install and run the Angular app

```powershell
cd 03-Angular-Projects/webtrans-angular
npm ci
npm start
```

Open `http://localhost:4200`.

`src/proxy.conf.json` forwards `/api/*` to `http://localhost:5633`, so the two
processes must use those ports unless you change the proxy and the API URL
together.

For a production-style bundle:

```powershell
npx ng build
```

## 5. Login

Use a valid Webtrans user. On `WEBTRANS_NCCGROUPTEST`, the `RCPL` user has its
original password restored. The login/session/menu objects live in the main
database, not in the reconciliation database.

## 6. Database configuration

The real `04-DevProjects/LogisticsUI/appsettings.json` is **git-ignored**.
Create it from the committed template and fill in your local values:

```powershell
Copy-Item 04-DevProjects/LogisticsUI/appsettings.example.json 04-DevProjects/LogisticsUI/appsettings.json
```

It has two connection settings:

```json
"Webtrans_Main_MSSQL_Conn": "Server=<server>,<port>;Initial Catalog=<main-database>;User Id=<user>;Password=<password>;trustServerCertificate=true;",
"Webtrans_Recon_MSSQL_Conn": "Server=<server>,<port>;Initial Catalog=<recon-database>;User Id=<user>;Password=<password>;trustServerCertificate=true;",
"Webtrans_Recon_Label": "<label>"
```

- Main connection: login, session, menu, and the rest of the application.
- Recon connection: GST reconciliation tables and the legacy book data.
- If `Webtrans_Recon_MSSQL_Conn` is blank, reconciliation falls back to the
  main connection.

If the new machine cannot reach the current SQL Server, point these two
connection strings at the local/restored databases.
**Never commit real connection strings, passwords or API keys.**

### Reconciliation schema

The reconciliation database must contain the objects created by:

```text
05-SqlScripts/03-Migration/Reconciliation/TBL_RECON_GST.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract_legacy.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run_2b.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gstr3b_control_run.sql
```

Run them once against the reconciliation database. The schema script is
idempotent.

The base databases themselves are not created by this repository. A machine
that cannot reach the existing SQL Server needs a backup/restore of the
relevant Webtrans database first.

## 7. What was verified from a fresh clone

- `dotnet build 04-DevProjects/LogisticsUI/LogisticsUI.sln` - succeeded.
- `npm ci` - installed 994 packages.
- `npx ng build --configuration development` - succeeded.
- The cloned API was started on port `5635` and
  `getGstReconPageData` returned:
  - `Result = 1`
  - `ReconSource = FTCUAT`
  - `SchemaVariant = LEGACY`
  - `LatestPeriod = 2025-12`
  - `CompanyName = FAST TRANSPORT CARRIER PVT LTD`

## 8. Environment-specific notes

- `ApiLogPath1` (`F:\log`) is present in `appsettings.json` but unused. Logs go
  to `wwwroot/ApiLog` under the application content root.
- `ConsolidateEwaybillApiUrl`, `Vision`, and similar integrations need network
  access. They are not required for the GST reconciliation screen.
- The two root-level `package-lock.json` files in the working copy are not part
  of this branch. Use `03-Angular-Projects/webtrans-angular/package-lock.json`.
- Do not commit `bin/`, `obj/`, `node_modules/`, or local log files.

## 9. Troubleshooting

| Symptom | Check |
| --- | --- |
| `dotnet` not found | Install the .NET 6 SDK and reopen the terminal. |
| `ng` not found | Run `npm ci` in `03-Angular-Projects/webtrans-angular`, then use `npx ng`. |
| API returns HTTP 400 with `DataInPackets` conversion error | Every value in `DataInPackets` must be a string. |
| Login fails | Check `Webtrans_Main_MSSQL_Conn`, the SQL login, and that the migrated framework objects exist. |
| GST screen shows no data | Check `Webtrans_Recon_MSSQL_Conn`, the recon schema deployment, and the selected return period. |
| Purchase buttons disabled | Purchase reconciliation is enabled for the `LEGACY` FTCUAT schema, not `MIGRATED`. |
