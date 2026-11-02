# WebTransRegistrationApi

ASP.NET Core 8 minimal API that resolves a **registration code** to a client's service URL, logo, POD URLs and
version info. Replaces the old `GET api/Clients/ValidateUser` for new clients (the old host is untouched).

| Route | Purpose |
|---|---|
| `POST /api/v1/registrations/resolve` body `{"code":"..."}` | 200 camelCase payload, 400 invalid code, 404 unknown, 429 rate-limited, 500 ProblemDetails |
| `POST /api/v1/app/update-check` body `{"code","installId","versionCode","versionName"}` | MAJOR/MINOR app update: 200 `{status: none|optional|mandatory, ...}`, 400 invalid, 404 unknown client, 429 (own limit `UpdateCheckRateLimit:*`, default 120/min/IP). Records the install version per client. Needs `sql/002_app_update_versions.sql` |
| `GET /health` | liveness |
| `GET /api/Clients/ValidateUser?ClientCode=` | optional legacy shim, old PascalCase contract; off unless `Compat:EnableLegacyValidateUser=true` |

Data comes from the existing stored procedure `Sp_GetCompanyUrl @ClientCode` (columns read: ClientCode, ClientName,
ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate; NULL-safe). Positive results are cached 60 s.

## Configuration (no secrets in source)
Connection string: env var `ConnectionStrings__DBConnection`, `dotnet user-secrets set ConnectionStrings:DBConnection "..."`, or a
git-ignored `appsettings.Local.json` / `appsettings.Production.json` (see `appsettings.Example.json`).
Other keys: `RateLimit:PermitLimit` (20) / `WindowSeconds` (60) per IP, `Cors:AllowedOrigins`, `Https:Redirect`,
`ForwardedHeaders:Enabled` (set when behind IIS/a proxy so rate limiting sees the client IP).

## Run
```bash
# real registry
dotnet run --project src/WebTransRegistrationApi
# local demo rows (no database)
ASPNETCORE_ENVIRONMENT=Demo ASPNETCORE_URLS=http://localhost:5080 dotnet run --project src/WebTransRegistrationApi --no-launch-profile
dotnet test
```
```bash
curl -X POST http://localhost:5080/api/v1/registrations/resolve -H "Content-Type: application/json" -d '{"code":"DEMO@1"}'
```

## Publish
`dotnet publish src/WebTransRegistrationApi -c Release -o publish`
- **IIS**: install the .NET 8 Hosting Bundle, create a site pointing at `publish`, set `ConnectionStrings__DBConnection` as an
  environment variable on the app pool / in `web.config` `environmentVariables` (not committed), set `ForwardedHeaders__Enabled=true`.
- **Kestrel**: `ASPNETCORE_URLS=http://0.0.0.0:5080 dotnet WebTransRegistrationApi.dll` behind a TLS-terminating proxy.

## Security notes
- The code travels in the POST body so it stays out of access logs; logs only ever contain a masked form (`AN***`).
- The current host is plain http: codes and the returned service URL cross the network in clear text. Enable
  `Https:Redirect` and serve over TLS; the Android app allows cleartext today only because other client hosts need it.
- The legacy GET shim puts the code in the URL (and logs); keep it off unless old clients need it.
