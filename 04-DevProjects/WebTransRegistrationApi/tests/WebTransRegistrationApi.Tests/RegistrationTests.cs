using System.Data;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging.Abstractions;
using WebTransRegistrationApi.Data;
using WebTransRegistrationApi.Models;
using WebTransRegistrationApi.Services;

namespace WebTransRegistrationApi.Tests;

public sealed class FakeRepository : IRegistrationRepository
{
    public int Calls;
    public Dictionary<string, RegistrationRecord> Rows { get; } = new(StringComparer.OrdinalIgnoreCase);
    public Task<RegistrationRecord?> FindAsync(string code, CancellationToken ct)
    {
        Interlocked.Increment(ref Calls);
        return Task.FromResult(Rows.TryGetValue(code, out var r) ? r : null);
    }
}

public class ServiceTests
{
    private static (RegistrationService svc, FakeRepository repo) Make()
    {
        var repo = new FakeRepository();
        repo.Rows["ANVITA@23"] = new("ANVITA@23", "ANVITA", "http://svc.example.test/NG/", "https://x/logo.png", "http://pod/", "http://gd/", "11", true, "https://x/icon.png");
        return (new RegistrationService(repo, new MemoryCache(new MemoryCacheOptions()), NullLogger<RegistrationService>.Instance), repo);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("bad code")]
    [InlineData("a;drop table")]
    [InlineData("é")]
    public async Task Invalid_codes_are_rejected_without_touching_the_repository(string? code)
    {
        var (svc, repo) = Make();
        Assert.Equal(ResolveStatus.Invalid, (await svc.ResolveAsync(code, default)).Status);
        Assert.Equal(0, repo.Calls);
    }

    [Fact]
    public async Task Code_longer_than_64_is_rejected_and_64_is_allowed()
    {
        var (svc, _) = Make();
        Assert.Equal(ResolveStatus.Invalid, (await svc.ResolveAsync(new string('A', 65), default)).Status);
        Assert.Equal(ResolveStatus.NotFound, (await svc.ResolveAsync(new string('A', 64), default)).Status);
    }

    [Fact]
    public async Task Unknown_code_is_not_found_and_not_cached()
    {
        var (svc, repo) = Make();
        Assert.Equal(ResolveStatus.NotFound, (await svc.ResolveAsync("NOPE", default)).Status);
        await svc.ResolveAsync("NOPE", default);
        Assert.Equal(2, repo.Calls);
    }

    [Fact]
    public async Task Success_maps_all_fields_and_matches_case_insensitively_with_trim()
    {
        var (svc, _) = Make();
        var r = await svc.ResolveAsync("  anvita@23 ", default);
        Assert.Equal(ResolveStatus.Found, r.Status);
        Assert.Equal(new RegistrationResponse("ANVITA@23", "ANVITA", "http://svc.example.test/NG/", "https://x/logo.png", "https://x/icon.png", "http://pod/", "http://gd/", "11", true), r.Registration);
    }

    [Fact]
    public async Task Second_lookup_is_served_from_cache()
    {
        var (svc, repo) = Make();
        await svc.ResolveAsync("ANVITA@23", default);
        await svc.ResolveAsync("anvita@23", default);
        Assert.Equal(1, repo.Calls);
    }

    [Fact]
    public void Codes_are_masked_for_logs()
    {
        Assert.Equal("AN***", RegistrationService.Mask("ANVITA@23"));
        Assert.DoesNotContain("VITA", RegistrationService.Mask("ANVITA@23"));
    }

    [Fact]
    public void Row_with_NULL_columns_and_NULL_flag_maps_null_safely()
    {
        var table = new DataTable();
        foreach (var c in new[] { "ClientCode", "ClientName", "ServiceUrl", "LogoImage", "PodUrl", "GAPI_PodUrl", "AppVersion" }) table.Columns.Add(c, typeof(string));
        table.Columns.Add("ForceUpdate", typeof(bool));
        table.Rows.Add("X1", DBNull.Value, "http://s/", DBNull.Value, DBNull.Value, DBNull.Value, DBNull.Value, DBNull.Value);
        using var reader = table.CreateDataReader();
        reader.Read();
        var rec = SqlRegistrationRepository.Map(reader);
        Assert.Equal("X1", rec.ClientCode);
        Assert.Null(rec.ClientName);
        Assert.Null(rec.LogoImage);
        Assert.Null(rec.AppVersion);
        Assert.False(rec.ForceUpdate);
    }

    [Fact]
    public void Missing_columns_and_numeric_flag_are_tolerated()
    {
        var table = new DataTable();
        table.Columns.Add("ClientCode", typeof(string));
        table.Columns.Add("ForceUpdate", typeof(int));
        table.Rows.Add("X2", 1);
        using var reader = table.CreateDataReader();
        reader.Read();
        var rec = SqlRegistrationRepository.Map(reader);
        Assert.True(rec.ForceUpdate);
        Assert.Null(rec.ServiceUrl);
    }
}

public class EndpointTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly FakeRepository _repo = new();
    private readonly WebApplicationFactory<Program> _factory;

    public EndpointTests(WebApplicationFactory<Program> factory)
    {
        _repo.Rows["ANVITA@23"] = new("ANVITA@23", "ANVITA", "http://svc.example.test/NG/", null, null, null, null, false);
        _factory = factory.WithWebHostBuilder(b =>
        {
            b.UseEnvironment("Testing");
            b.UseSetting("RateLimit:PermitLimit", "5");
            b.UseSetting("Compat:EnableLegacyValidateUser", "true");
            b.ConfigureServices(s => { s.RemoveAll<IRegistrationRepository>(); s.AddSingleton<IRegistrationRepository>(_repo); });
        });
    }

    private static StringContent Json(string code) => new($"{{\"code\":\"{code}\"}}", System.Text.Encoding.UTF8, "application/json");

    [Fact]
    public async Task Health_is_ok()
    {
        var res = await _factory.CreateClient().GetAsync("/health");
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
    }

    [Fact]
    public async Task Resolve_success_returns_camelCase_with_null_columns()
    {
        var res = await _factory.CreateClient().PostAsync("/api/v1/registrations/resolve", Json("ANVITA@23"));
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
        using var doc = JsonDocument.Parse(await res.Content.ReadAsStringAsync());
        var root = doc.RootElement;
        Assert.Equal("ANVITA@23", root.GetProperty("clientCode").GetString());
        Assert.Equal("http://svc.example.test/NG/", root.GetProperty("serviceUrl").GetString());
        Assert.Equal(JsonValueKind.Null, root.GetProperty("logoUrl").ValueKind);
        Assert.False(root.GetProperty("forceUpdate").GetBoolean());
        Assert.False(root.TryGetProperty("message", out _));
    }

    [Theory]
    [InlineData("")]
    [InlineData("bad code!")]
    public async Task Resolve_invalid_code_is_400(string code)
    {
        var res = await _factory.CreateClient().PostAsync("/api/v1/registrations/resolve", Json(code));
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }

    [Fact]
    public async Task Resolve_missing_body_is_400()
    {
        var res = await _factory.CreateClient().PostAsync("/api/v1/registrations/resolve", new StringContent("{}", System.Text.Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }

    [Fact]
    public async Task Resolve_unknown_code_is_404()
    {
        var res = await _factory.CreateClient().PostAsync("/api/v1/registrations/resolve", Json("UNKNOWN"));
        Assert.Equal(HttpStatusCode.NotFound, res.StatusCode);
    }

    [Fact]
    public async Task Legacy_shim_keeps_the_PascalCase_contract()
    {
        var client = _factory.CreateClient();
        var ok = JsonDocument.Parse(await client.GetStringAsync("/api/Clients/ValidateUser?ClientCode=ANVITA@23")).RootElement;
        Assert.Equal("Response Success", ok.GetProperty("Message").GetString());
        Assert.True(ok.GetProperty("Issaved").GetBoolean());
        Assert.Equal("http://svc.example.test/NG/", ok.GetProperty("URL").GetString());
        var bad = JsonDocument.Parse(await client.GetStringAsync("/api/Clients/ValidateUser?ClientCode=NOPE")).RootElement;
        Assert.Equal("Response Failed,Invalid Credentials", bad.GetProperty("Message").GetString());
        var empty = JsonDocument.Parse(await client.GetStringAsync("/api/Clients/ValidateUser")).RootElement;
        Assert.Equal("ClientCode is mandatory", empty.GetProperty("Message").GetString());
    }

    [Fact]
    public async Task Sixth_request_in_the_window_is_429()
    {
        var factory = _factory.WithWebHostBuilder(b => b.UseSetting("RateLimit:PermitLimit", "5"));
        var client = factory.CreateClient();
        var codes = new List<HttpStatusCode>();
        for (var i = 0; i < 6; i++) codes.Add((await client.PostAsync("/api/v1/registrations/resolve", Json("ANVITA@23"))).StatusCode);
        Assert.Equal(HttpStatusCode.TooManyRequests, codes[5]);
        Assert.All(codes.Take(5), c => Assert.Equal(HttpStatusCode.OK, c));
    }
}
