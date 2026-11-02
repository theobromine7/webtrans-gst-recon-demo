using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging.Abstractions;
using WebTransRegistrationApi.Data;
using WebTransRegistrationApi.Models;
using WebTransRegistrationApi.Services;

namespace WebTransRegistrationApi.Tests;

public sealed class FakeAppUpdateRepository : IAppUpdateRepository
{
    public readonly List<(string Code, Guid InstallId, int VersionCode, string? VersionName)> Reports = new();
    public HashSet<string> Clients { get; } = new(StringComparer.OrdinalIgnoreCase) { "ANVITA@23" };
    public AppReleaseInfo Info { get; set; } = new(5, "2.1.0", "MINOR", "minor notes", 4, "2.0.0", "major notes");

    public Task<AppReleaseInfo?> CheckAsync(string code, Guid installId, int versionCode, string? versionName, CancellationToken ct)
    {
        if (!Clients.Contains(code)) return Task.FromResult<AppReleaseInfo?>(null);
        lock (Reports) Reports.Add((code, installId, versionCode, versionName));
        return Task.FromResult<AppReleaseInfo?>(Info);
    }
}

public class AppUpdateDecisionTests
{
    private static readonly AppReleaseInfo Info = new(5, "2.1.0", "MINOR", "minor notes", 4, "2.0.0", "major notes");

    [Theory]
    [InlineData(1, "mandatory")]   // below the newest MAJOR (4)
    [InlineData(3, "mandatory")]
    [InlineData(4, "optional")]    // has the MAJOR, a newer MINOR (5) exists
    [InlineData(5, "none")]
    [InlineData(6, "none")]        // a build newer than anything live (e.g. a tester's device)
    public void Status_follows_major_then_minor(int current, string expected) =>
        Assert.Equal(expected, AppUpdateService.Decide(current, Info, "s").Status);

    [Fact]
    public void Mandatory_shows_the_major_notes_and_optional_the_latest_notes()
    {
        Assert.Equal("major notes", AppUpdateService.Decide(1, Info, null).ReleaseNotes);
        Assert.Equal("minor notes", AppUpdateService.Decide(4, Info, null).ReleaseNotes);
        Assert.Null(AppUpdateService.Decide(5, Info, null).ReleaseNotes);
    }

    [Fact]
    public void No_live_release_means_up_to_date()
    {
        var empty = new AppReleaseInfo(null, null, null, null, null, null, null);
        Assert.Equal("none", AppUpdateService.Decide(1, empty, null).Status);
    }

    [Fact]
    public void Latest_release_being_the_major_is_mandatory_with_its_notes()
    {
        var majorOnly = new AppReleaseInfo(4, "2.0.0", "MAJOR", "major notes", 4, "2.0.0", "major notes");
        var r = AppUpdateService.Decide(3, majorOnly, null);
        Assert.Equal("mandatory", r.Status);
        Assert.Equal(4, r.MinRequiredVersionCode);
    }

    [Theory]
    [InlineData(null, "11111111-1111-1111-1111-111111111111", 3)]          // no code
    [InlineData("bad code!", "11111111-1111-1111-1111-111111111111", 3)]   // illegal characters
    [InlineData("ANVITA@23", "not-a-guid", 3)]
    [InlineData("ANVITA@23", "00000000-0000-0000-0000-000000000000", 3)]
    [InlineData("ANVITA@23", "11111111-1111-1111-1111-111111111111", 0)]   // no version
    public async Task Invalid_requests_are_rejected_without_recording(string? code, string installId, int versionCode)
    {
        var repo = new FakeAppUpdateRepository();
        var svc = new AppUpdateService(repo, new ConfigurationBuilder().Build(), NullLogger<AppUpdateService>.Instance);
        var result = await svc.CheckAsync(new UpdateCheckRequest(code, installId, versionCode, "1.0.0"), default);
        Assert.Equal(UpdateCheckStatus.Invalid, result.Status);
        Assert.Empty(repo.Reports);
    }

    [Fact]
    public async Task Valid_request_is_recorded_and_uses_the_configured_store_url()
    {
        var repo = new FakeAppUpdateRepository();
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?> { ["App:StoreUrl"] = "https://store.example/app" }).Build();
        var svc = new AppUpdateService(repo, config, NullLogger<AppUpdateService>.Instance);
        var result = await svc.CheckAsync(new UpdateCheckRequest(" ANVITA@23 ", "11111111-1111-1111-1111-111111111111", 3, " 1.2.0 "), default);
        Assert.Equal(UpdateCheckStatus.Ok, result.Status);
        Assert.Equal("https://store.example/app", result.Response!.StoreUrl);
        var report = Assert.Single(repo.Reports);
        Assert.Equal(("ANVITA@23", Guid.Parse("11111111-1111-1111-1111-111111111111"), 3, "1.2.0"), report);
    }
}

public class AppUpdateEndpointTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly FakeAppUpdateRepository _repo = new();
    private readonly WebApplicationFactory<Program> _factory;

    public AppUpdateEndpointTests(WebApplicationFactory<Program> factory)
    {
        _factory = factory.WithWebHostBuilder(b =>
        {
            b.UseEnvironment("Testing");
            b.UseSetting("UpdateCheckRateLimit:PermitLimit", "3");
            b.ConfigureServices(s =>
            {
                s.RemoveAll<IRegistrationRepository>(); s.AddSingleton<IRegistrationRepository>(new FakeRepository());
                s.RemoveAll<IAppUpdateRepository>(); s.AddSingleton<IAppUpdateRepository>(_repo);
            });
        });
    }

    private static StringContent Body(string code, int versionCode) => new(
        $"{{\"code\":\"{code}\",\"installId\":\"11111111-1111-1111-1111-111111111111\",\"versionCode\":{versionCode},\"versionName\":\"1.0.0\"}}",
        System.Text.Encoding.UTF8, "application/json");

    [Fact]
    public async Task Mandatory_response_is_camelCase()
    {
        var res = await _factory.CreateClient().PostAsync("/api/v1/app/update-check", Body("ANVITA@23", 1));
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
        var root = JsonDocument.Parse(await res.Content.ReadAsStringAsync()).RootElement;
        Assert.Equal("mandatory", root.GetProperty("status").GetString());
        Assert.Equal(4, root.GetProperty("minRequiredVersionCode").GetInt32());
        Assert.Equal("2.1.0", root.GetProperty("latestVersionName").GetString());
        Assert.Equal(AppUpdateService.DefaultStoreUrl, root.GetProperty("storeUrl").GetString());
    }

    [Fact]
    public async Task Unknown_client_is_404_and_bad_body_is_400()
    {
        var client = _factory.CreateClient();
        Assert.Equal(HttpStatusCode.NotFound, (await client.PostAsync("/api/v1/app/update-check", Body("UNKNOWN", 1))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PostAsync("/api/v1/app/update-check",
            new StringContent("{\"code\":\"ANVITA@23\"}", System.Text.Encoding.UTF8, "application/json"))).StatusCode);
    }

    [Fact]
    public async Task Has_its_own_rate_limit()
    {
        var factory = _factory.WithWebHostBuilder(b => b.UseSetting("UpdateCheckRateLimit:PermitLimit", "3"));
        var client = factory.CreateClient();
        var codes = new List<HttpStatusCode>();
        for (var i = 0; i < 4; i++) codes.Add((await client.PostAsync("/api/v1/app/update-check", Body("ANVITA@23", 5))).StatusCode);
        Assert.Equal(HttpStatusCode.TooManyRequests, codes[3]);
        Assert.All(codes.Take(3), c => Assert.Equal(HttpStatusCode.OK, c));
    }
}
