using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

public interface IAppUpdateRepository
{
    /// <summary>
    /// Records that <paramref name="installId"/> of client <paramref name="code"/> runs <paramref name="versionCode"/> and
    /// returns the live release info, or null when the client code is not registered (nothing is recorded then).
    /// </summary>
    Task<AppReleaseInfo?> CheckAsync(string code, Guid installId, int versionCode, string? versionName, CancellationToken ct);
}
