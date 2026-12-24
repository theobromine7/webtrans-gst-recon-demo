using Microsoft.AspNetCore.Http;
using LogisticsCoreApi;
using Microsoft.Extensions.Configuration;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.AspNetCore.Http.Features;
using Azure.Core;
using LogisticsCoreApi.ExternalDataServices;
using EwayBillUtility.Core.Configuration;
using EwayBillUtility.Core.Extensions;
var oBuilder = WebApplication.CreateBuilder(args);

oBuilder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAllOrigins", builder =>
    {
        builder.AllowAnyOrigin()   // Allow all origins
               .AllowAnyMethod()   // Allow any HTTP method
               .AllowAnyHeader();  // Allow any header
    });
});

oBuilder.Services.Configure<IISServerOptions>(oOptions =>
{
    oOptions.MaxRequestBodySize = int.MaxValue;
});

oBuilder.Services.AddControllers().AddJsonOptions(options =>
{
    options.JsonSerializerOptions.PropertyNamingPolicy = null;
});
// E-Way Bill utility - uses the main DB (Webtrans_Main_MSSQL_Conn) unless EwayBillUtility:ConnectionString is set
oBuilder.Services.AddEwayBillUtility(oBuilder.Configuration);
oBuilder.Services.PostConfigure<EwayBillUtilityOptions>(oOptions =>
{
    if (string.IsNullOrWhiteSpace(oOptions.ConnectionString))
    {
        oOptions.ConnectionString = oBuilder.Configuration["Webtrans_Main_MSSQL_Conn"];
    }
});
oBuilder.Services.AddScoped<ExternalAPI>();

oBuilder.Services.AddDistributedMemoryCache();

oBuilder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromSeconds(1200);
    options.Cookie.HttpOnly = true;
    options.Cookie.IsEssential = true;
});

oBuilder.Services.Configure<KestrelServerOptions>(options =>
{
    options.Limits.MaxRequestBodySize = int.MaxValue;
});



var oApp = oBuilder.Build();
oApp.UseDefaultFiles();
oApp.UseStaticFiles();
oApp.UseRouting();
oApp.MapControllers();
oApp.UseCors("AllowAllOrigins"); // Use the CORS policy
oApp.UseSession();

oApp.UseEndpoints(endpoints =>
{
    string sLoginPagePath = getLoginPagePath();

    if (string.IsNullOrEmpty(sLoginPagePath))
    {
        endpoints.MapGet(
            "/", () => "Base Dot.Net Core Website here: "
            + "\n" + $"EnvironmentName: {oApp.Environment.EnvironmentName}"
            + "\n" + $"WebRootPath: {oApp.Environment.WebRootPath}"
        );
    }
    else
    {
        endpoints.MapGet("/", (HttpContext oContext) => oContext.Response.Redirect(sLoginPagePath));
    }
});

ConfigurationManager oConfiguration = oBuilder.Configuration;
AppGlobalConfigData.initializeAppGlobalConfigurations(oApp.Environment.WebRootPath, oConfiguration);
// AI chat provider (Claude) needs server config (Ai:Chat:* / Vision:Claude:*) at request time.
LogisticsCoreApi.DataServices.Ai.AiRuntime.Configuration = oConfiguration;

oApp.Run(async (oContext) =>
{
    string sAppUrl = oContext.Request.GetDisplayUrl();

    // For single-container deployments the Angular production build lives at wwwroot.
    // Serve its SPA entry point for non-API client routes (for example /App/GstReconciliation).
    if (HttpMethods.IsGet(oContext.Request.Method)
        && !oContext.Request.Path.StartsWithSegments("/api")
        && !Path.HasExtension(oContext.Request.Path.Value ?? ""))
    {
        string sRootIndex = Path.Combine(oApp.Environment.WebRootPath ?? "", "index.html");
        if (File.Exists(sRootIndex))
        {
            oContext.Response.ContentType = "text/html";
            await oContext.Response.SendFileAsync(sRootIndex);
            return;
        }
    }

    if (String.IsNullOrEmpty(AppGlobalConfigData.BASE_URL))
    {
        Dictionary<string, string> oAppStartInfo = new Dictionary<string, string>();
        string sMergedDotNetCoreVirtualPath = oBuilder.Configuration["MergedDotNetCoreVirtualPath"];

        sMergedDotNetCoreVirtualPath = String.IsNullOrEmpty(sMergedDotNetCoreVirtualPath) ? "" : sMergedDotNetCoreVirtualPath;

        AppGlobalConfigData.BASE_URL = $"{oContext.Request.Scheme}://{oContext.Request.Host}";
        if (!String.IsNullOrEmpty(sMergedDotNetCoreVirtualPath))
        {
            AppGlobalConfigData.BASE_URL = String.Format("{0}/{1}", AppGlobalConfigData.BASE_URL, sMergedDotNetCoreVirtualPath);
        }
        oAppStartInfo.Add("BASE_URL", AppGlobalConfigData.BASE_URL);
        oAppStartInfo.Add("MergedDotNetCoreVirtualPath", sMergedDotNetCoreVirtualPath);

        AppGlobalConfigData.applicationStartInfo(oAppStartInfo);
    }

    // Serve Angular index.html for all /ng routes except static files
    if (sAppUrl.Contains("/angular") &&
        !Path.HasExtension(oContext.Request.Path.Value ?? ""))
    {
        oContext.Response.ContentType = "text/html";
        await oContext.Response.SendFileAsync(Path.Combine(oApp.Environment.WebRootPath, "angular/index.html"));
        return;
    }
    //if ( sAppUrl.Contains("angular") && sAppUrl.Contains("LegacySessionId") ) {
    //    Console.WriteLine(oContext.Request.GetDisplayUrl() + "," + oContext.Response.ContentType);
    //    oContext.Response.ContentType = "text/html";
    //    await oContext.Response.SendFileAsync(Path.Combine(oApp.Environment.WebRootPath, "angular/index.html"));
    //}
});

oApp.Run();

string getLoginPagePath()
{
    string? sRetValue = oBuilder.Configuration["LoginPagePath"];
    Console.WriteLine(String.Format("Login page path value = '{0}' IsNull = {1}", sRetValue, String.IsNullOrEmpty(sRetValue)));
    return sRetValue;
}

