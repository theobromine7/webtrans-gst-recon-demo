namespace WebTransRegistrationApi.Models;

/// <summary>One row of the registry as returned by Sp_GetCompanyUrl. Every text column may be NULL.</summary>
public sealed record RegistrationRecord(
    string? ClientCode,
    string? ClientName,
    string? ServiceUrl,
    string? LogoImage,
    string? PodUrl,
    string? GoogleDrivePodUrl,
    string? AppVersion,
    bool ForceUpdate,
    string? IconUrl = null);

public sealed record ResolveRequest(string? Code);

/// <summary>Response of POST /api/v1/registrations/resolve (camelCase on the wire).</summary>
public sealed record RegistrationResponse(
    string ClientCode,
    string? ClientName,
    string? ServiceUrl,
    string? LogoUrl,
    string? IconUrl,
    string? PodApiUrl,
    string? GoogleDrivePodUrl,
    string? LatestAppVersion,
    bool ForceUpdate);

/// <summary>The old ValidateUser contract, byte-compatible (PascalCase, same property names and order).</summary>
public sealed class LegacyClientResponse
{
    public string? ClientCode { get; set; }
    public string? URL { get; set; }
    public string? ClientName { get; set; }
    public string? LogoImage { get; set; }
    public string? PODAPIUrl { get; set; }
    public string? GoogleDrivePODUrl { get; set; }
    public string? LetestApkVersion { get; set; }
    public bool IsForceUpdate { get; set; }
    public string? Message { get; set; }
    public string? ApkVersion { get; set; }
    public bool Issaved { get; set; }
}

/// <summary>Body of POST /api/v1/app/update-check. VersionCode is the Android versionCode of the installed app.</summary>
public sealed record UpdateCheckRequest(string? Code, string? InstallId, int VersionCode, string? VersionName);

/// <summary>What Sp_App_CheckUpdate returns: the newest live release and the newest live MAJOR (both may be null).</summary>
public sealed record AppReleaseInfo(
    int? LatestVersionCode,
    string? LatestVersionName,
    string? LatestUpdateType,
    string? LatestReleaseNotes,
    int? MinRequiredVersionCode,
    string? MinRequiredVersionName,
    string? MajorReleaseNotes);

/// <summary>
/// Response of POST /api/v1/app/update-check (camelCase). Status: "none" (up to date), "optional" (a newer MINOR the
/// user may skip) or "mandatory" (installed version is below the newest live MAJOR; the app blocks until updated).
/// </summary>
public sealed record UpdateCheckResponse(
    string Status,
    int CurrentVersionCode,
    int? LatestVersionCode,
    string? LatestVersionName,
    int? MinRequiredVersionCode,
    string? MinRequiredVersionName,
    string? ReleaseNotes,
    string? StoreUrl);

public enum UpdateCheckStatus { Ok, Invalid, NotFound }

public sealed record UpdateCheckResult(UpdateCheckStatus Status, UpdateCheckResponse? Response = null);

public enum ResolveStatus { Found, Invalid, NotFound }

public sealed record ResolveResult(ResolveStatus Status, RegistrationResponse? Registration = null);
