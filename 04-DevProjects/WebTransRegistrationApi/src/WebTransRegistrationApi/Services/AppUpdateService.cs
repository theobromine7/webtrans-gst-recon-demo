using WebTransRegistrationApi.Data;
using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Services;

public interface IAppUpdateService
{
    Task<UpdateCheckResult> CheckAsync(UpdateCheckRequest? request, CancellationToken ct);
}

/// <summary>
/// MAJOR / MINOR update decision. One app serves every client, so releases are global:
///   installed &lt; newest live MAJOR   -> "mandatory" (the app blocks until updated)
///   installed &lt; newest live release -> "optional"  (a MINOR the user may skip)
///   otherwise                        -> "none"
/// Every call also records the install's version against its client (Sp_App_CheckUpdate), so the registry DB shows
/// which client runs which version. Not cached: each call is a report.
/// </summary>
public sealed class AppUpdateService : IAppUpdateService
{
    public const string DefaultStoreUrl = "https://play.google.com/store/apps/details?id=com.rafai.WebTransV2";

    private readonly IAppUpdateRepository _repository;
    private readonly ILogger<AppUpdateService> _logger;
    private readonly string _storeUrl;

    public AppUpdateService(IAppUpdateRepository repository, IConfiguration config, ILogger<AppUpdateService> logger)
    {
        _repository = repository;
        _logger = logger;
        var configured = config["App:StoreUrl"];
        _storeUrl = string.IsNullOrWhiteSpace(configured) ? DefaultStoreUrl : configured.Trim();
    }

    public async Task<UpdateCheckResult> CheckAsync(UpdateCheckRequest? request, CancellationToken ct)
    {
        var code = RegistrationService.Normalise(request?.Code);
        var versionName = request?.VersionName?.Trim();
        if (code is null || request is null || request.VersionCode <= 0
            || !Guid.TryParse(request.InstallId, out var installId) || installId == Guid.Empty
            || versionName is { Length: > 20 })
        {
            _logger.LogInformation("Update check rejected: invalid request ({Code})", RegistrationService.Mask(request?.Code?.Trim()));
            return new UpdateCheckResult(UpdateCheckStatus.Invalid);
        }

        var info = await _repository.CheckAsync(code, installId, request.VersionCode, string.IsNullOrEmpty(versionName) ? null : versionName, ct);
        if (info is null)
        {
            _logger.LogInformation("Update check for unknown client ({Code})", RegistrationService.Mask(code));
            return new UpdateCheckResult(UpdateCheckStatus.NotFound);
        }
        return new UpdateCheckResult(UpdateCheckStatus.Ok, Decide(request.VersionCode, info, _storeUrl));
    }

    public static UpdateCheckResponse Decide(int current, AppReleaseInfo info, string? storeUrl)
    {
        if (info.MinRequiredVersionCode is int min && current < min)
            return new UpdateCheckResponse("mandatory", current, info.LatestVersionCode, info.LatestVersionName,
                min, info.MinRequiredVersionName, info.MajorReleaseNotes ?? info.LatestReleaseNotes, storeUrl);
        if (info.LatestVersionCode is int latest && current < latest)
            return new UpdateCheckResponse("optional", current, latest, info.LatestVersionName,
                info.MinRequiredVersionCode, info.MinRequiredVersionName, info.LatestReleaseNotes, storeUrl);
        return new UpdateCheckResponse("none", current, info.LatestVersionCode, info.LatestVersionName,
            info.MinRequiredVersionCode, info.MinRequiredVersionName, null, storeUrl);
    }
}
