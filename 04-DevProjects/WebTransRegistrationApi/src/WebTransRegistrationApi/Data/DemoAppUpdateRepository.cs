using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

/// <summary>
/// Local-only stand-in for Sp_App_CheckUpdate (Registry:Provider = Demo): live releases come from configuration
/// (Registry:DemoReleases), known clients from the demo registry. Nothing is recorded.
/// </summary>
public sealed class DemoAppUpdateRepository : IAppUpdateRepository
{
    public sealed record Release(int VersionCode, string VersionName, string UpdateType, string? Notes);

    private readonly IRegistrationRepository _clients;
    private readonly IReadOnlyList<Release> _releases;

    public DemoAppUpdateRepository(IRegistrationRepository clients, IEnumerable<Release> releases)
    {
        _clients = clients;
        _releases = releases.OrderByDescending(r => r.VersionCode).ToList();
    }

    public async Task<AppReleaseInfo?> CheckAsync(string code, Guid installId, int versionCode, string? versionName, CancellationToken ct)
    {
        if (await _clients.FindAsync(code, ct) is null) return null;
        var latest = _releases.FirstOrDefault();
        var major = _releases.FirstOrDefault(r => string.Equals(r.UpdateType, "MAJOR", StringComparison.OrdinalIgnoreCase));
        return new AppReleaseInfo(latest?.VersionCode, latest?.VersionName, latest?.UpdateType, latest?.Notes,
            major?.VersionCode, major?.VersionName, major?.Notes);
    }
}
