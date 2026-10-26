using System.Threading.RateLimiting;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.ResponseCompression;
using WebTransRegistrationApi.Data;
using WebTransRegistrationApi.Models;
using WebTransRegistrationApi.Services;

var builder = WebApplication.CreateBuilder(args);
var config = builder.Configuration;

// Optional git-ignored local overrides (connection strings etc.). Env vars and user-secrets also work.
config.AddJsonFile("appsettings.Local.json", optional: true, reloadOnChange: true);

builder.Services.AddMemoryCache();
builder.Services.AddProblemDetails();
builder.Services.AddSingleton<IRegistrationService, RegistrationService>();
builder.Services.AddSingleton<IAppUpdateService, AppUpdateService>();

// Registry provider: "Sql" (default, Sp_GetCompanyUrl) or "Demo" (local rows from configuration).
if (string.Equals(config["Registry:Provider"], "Demo", StringComparison.OrdinalIgnoreCase))
{
    var rows = config.GetSection("Registry:DemoRows").GetChildren().Select(c => new RegistrationRecord(
        c["ClientCode"], c["ClientName"], c["ServiceUrl"], c["LogoImage"], c["PodUrl"],
        c["GAPI_PodUrl"], c["AppVersion"], bool.TryParse(c["ForceUpdate"], out var f) && f, c["IconUrl"])).ToList();
    builder.Services.AddSingleton<IRegistrationRepository>(new DemoRegistrationRepository(rows));
    var releases = config.GetSection("Registry:DemoReleases").GetChildren().Select(c => new DemoAppUpdateRepository.Release(
        int.TryParse(c["VersionCode"], out var v) ? v : 0, c["VersionName"] ?? "", c["UpdateType"] ?? "MINOR", c["ReleaseNotes"])).ToList();
    builder.Services.AddSingleton<IAppUpdateRepository>(sp => new DemoAppUpdateRepository(sp.GetRequiredService<IRegistrationRepository>(), releases));
}
else
{
    var connectionString = config.GetConnectionString("DBConnection");
    if (string.IsNullOrWhiteSpace(connectionString) && !builder.Environment.IsEnvironment("Testing"))
        throw new InvalidOperationException(
            "ConnectionStrings:DBConnection is not configured (same name as the old Web.config). Set env var ConnectionStrings__DBConnection, user-secrets, or appsettings.Local.json.");
    builder.Services.AddSingleton<IRegistrationRepository>(
        new SqlRegistrationRepository(connectionString ?? "", config.GetValue("Registry:CommandTimeoutSeconds", 5)));
    builder.Services.AddSingleton<IAppUpdateRepository>(
        new SqlAppUpdateRepository(connectionString ?? "", config.GetValue("Registry:CommandTimeoutSeconds", 5)));
}

builder.Services.AddResponseCompression(o => { o.EnableForHttps = true; o.Providers.Add<GzipCompressionProvider>(); });

// The Capacitor/Ionic Android WebView sends these origins; always allowed (no credentials are involved).
var origins = (config.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? Array.Empty<string>())
    .Concat(new[] { "http://localhost", "https://localhost", "capacitor://localhost", "ionic://localhost" })
    .Distinct().ToArray();
builder.Services.AddCors(o => o.AddDefaultPolicy(p =>
{
    if (origins.Length > 0) p.WithOrigins(origins).WithMethods("GET", "POST").WithHeaders("Content-Type");
}));

builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.OnRejected = async (ctx, ct) =>
    {
        if (ctx.Lease.TryGetMetadata(MetadataName.RetryAfter, out var retry))
            ctx.HttpContext.Response.Headers.RetryAfter = ((int)retry.TotalSeconds).ToString();
        ctx.HttpContext.Response.StatusCode = StatusCodes.Status429TooManyRequests;
        await ctx.HttpContext.Response.WriteAsJsonAsync(new Microsoft.AspNetCore.Mvc.ProblemDetails
        {
            Status = 429, Title = "Too many requests",
        }, ct);
    };
    // Per-IP fixed window to stop code enumeration.
    o.AddPolicy("resolve", http => RateLimitPartition.GetFixedWindowLimiter(
        http.Connection.RemoteIpAddress?.ToString() ?? "unknown",
        _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = config.GetValue("RateLimit:PermitLimit", 20),
            Window = TimeSpan.FromSeconds(config.GetValue("RateLimit:WindowSeconds", 60)),
            QueueLimit = 0,
        }));
    // Update checks run on every app start/resume and a branch's phones often share one public IP, so this
    // limit is wider than "resolve" (which guards against code enumeration).
    o.AddPolicy("update-check", http => RateLimitPartition.GetFixedWindowLimiter(
        http.Connection.RemoteIpAddress?.ToString() ?? "unknown",
        _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = config.GetValue("UpdateCheckRateLimit:PermitLimit", 120),
            Window = TimeSpan.FromSeconds(config.GetValue("UpdateCheckRateLimit:WindowSeconds", 60)),
            QueueLimit = 0,
        }));
});

var app = builder.Build();

if (config.GetValue("ForwardedHeaders:Enabled", false))
    app.UseForwardedHeaders(new ForwardedHeadersOptions { ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto });

app.UseExceptionHandler(); // 500 -> ProblemDetails, no exception text leaked
if (config.GetValue("Https:Redirect", false)) app.UseHttpsRedirection();
app.UseResponseCompression();
app.UseCors();
app.UseRateLimiter();

if (string.Equals(config["Registry:Provider"], "Demo", StringComparison.OrdinalIgnoreCase))
    app.Logger.LogWarning("Registry:Provider=Demo - serving configured demo rows, NOT the real registry.");

// Client logos/icons: put them in wwwroot/assets/ and they are served at {site}/assets/<file> (also checks Assets/ at the project root).
app.UseStaticFiles(); // wwwroot
var assetsDir = Path.Combine(app.Environment.ContentRootPath, "Assets");
if (Directory.Exists(assetsDir))
    app.UseStaticFiles(new StaticFileOptions { FileProvider = new Microsoft.Extensions.FileProviders.PhysicalFileProvider(assetsDir), RequestPath = "/assets" });

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

app.MapPost("/api/v1/registrations/resolve", async (ResolveRequest? body, IRegistrationService service, CancellationToken ct) =>
{
    var result = await service.ResolveAsync(body?.Code, ct);
    return result.Status switch
    {
        ResolveStatus.Found => Results.Ok(result.Registration),
        ResolveStatus.Invalid => Results.Problem(statusCode: 400, title: "Invalid registration code"),
        _ => Results.Problem(statusCode: 404, title: "Registration not found"),
    };
}).RequireRateLimiting("resolve");

// MAJOR (mandatory) / MINOR (optional) app updates; also records which version each client's installs run.
app.MapPost("/api/v1/app/update-check", async (UpdateCheckRequest? body, IAppUpdateService service, CancellationToken ct) =>
{
    var result = await service.CheckAsync(body, ct);
    return result.Status switch
    {
        UpdateCheckStatus.Ok => Results.Ok(result.Response),
        UpdateCheckStatus.Invalid => Results.Problem(statusCode: 400, title: "Invalid update check"),
        _ => Results.Problem(statusCode: 404, title: "Registration not found"),
    };
}).RequireRateLimiting("update-check");

// Optional shim so the old host can be retired: same route and PascalCase contract as ValidateUser.
if (config.GetValue("Compat:EnableLegacyValidateUser", false))
{
    app.MapGet("/api/Clients/ValidateUser", async (string? ClientCode, IRegistrationService service, CancellationToken ct) =>
    {
        var result = string.IsNullOrEmpty(ClientCode) ? new ResolveResult(ResolveStatus.Invalid) : await service.ResolveAsync(ClientCode, ct);
        return Results.Json(RegistrationService.ToLegacy(ClientCode, result), new System.Text.Json.JsonSerializerOptions { PropertyNamingPolicy = null });
    }).RequireRateLimiting("resolve");
}

app.Run();

public partial class Program { }
