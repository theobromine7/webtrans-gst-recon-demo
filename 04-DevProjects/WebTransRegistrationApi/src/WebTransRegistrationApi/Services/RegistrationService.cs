using System.Text.RegularExpressions;
using Microsoft.Extensions.Caching.Memory;
using WebTransRegistrationApi.Data;
using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Services;

public interface IRegistrationService
{
    Task<ResolveResult> ResolveAsync(string? code, CancellationToken ct);
}

public sealed partial class RegistrationService : IRegistrationService
{
    public const int MaxCodeLength = 64;
    public static readonly TimeSpan CacheDuration = TimeSpan.FromSeconds(60);

    [GeneratedRegex("^[A-Za-z0-9@._-]+$")]
    private static partial Regex AllowedChars();

    private readonly IRegistrationRepository _repository;
    private readonly IMemoryCache _cache;
    private readonly ILogger<RegistrationService> _logger;

    public RegistrationService(IRegistrationRepository repository, IMemoryCache cache, ILogger<RegistrationService> logger)
    {
        _repository = repository;
        _cache = cache;
        _logger = logger;
    }

    /// <summary>Trims and validates; returns null when the code is empty, too long or has disallowed characters.</summary>
    public static string? Normalise(string? code)
    {
        var trimmed = code?.Trim();
        if (string.IsNullOrEmpty(trimmed) || trimmed.Length > MaxCodeLength || !AllowedChars().IsMatch(trimmed)) return null;
        return trimmed;
    }

    /// <summary>First two characters then asterisks, so logs never carry a usable code.</summary>
    public static string Mask(string? code)
    {
        if (string.IsNullOrEmpty(code)) return "(empty)";
        var visible = Math.Min(2, code.Length);
        return code[..visible] + "***";
    }

    public async Task<ResolveResult> ResolveAsync(string? code, CancellationToken ct)
    {
        var normalised = Normalise(code);
        if (normalised is null)
        {
            _logger.LogInformation("Registration rejected: invalid code format ({Code})", Mask(code?.Trim()));
            return new ResolveResult(ResolveStatus.Invalid);
        }

        var key = "reg:" + normalised.ToUpperInvariant();
        if (_cache.TryGetValue(key, out RegistrationResponse? cached) && cached is not null)
            return new ResolveResult(ResolveStatus.Found, cached);

        var row = await _repository.FindAsync(normalised, ct);
        if (row is null || string.IsNullOrWhiteSpace(row.ClientCode))
        {
            _logger.LogInformation("Registration not found ({Code})", Mask(normalised));
            return new ResolveResult(ResolveStatus.NotFound);
        }

        var response = new RegistrationResponse(
            row.ClientCode!, row.ClientName, row.ServiceUrl, row.LogoImage, row.IconUrl,
            row.PodUrl, row.GoogleDrivePodUrl, row.AppVersion, row.ForceUpdate);
        _cache.Set(key, response, CacheDuration); // positive results only
        _logger.LogInformation("Registration resolved ({Code})", Mask(normalised));
        return new ResolveResult(ResolveStatus.Found, response);
    }

    /// <summary>The old PascalCase contract, including its message strings.</summary>
    public static LegacyClientResponse ToLegacy(string? requestedCode, ResolveResult result)
    {
        if (string.IsNullOrEmpty(requestedCode)) return new LegacyClientResponse { Message = "ClientCode is mandatory" };
        if (result.Status != ResolveStatus.Found || result.Registration is not { } r)
            return new LegacyClientResponse { Message = "Response Failed,Invalid Credentials" };
        return new LegacyClientResponse
        {
            ClientCode = r.ClientCode, URL = r.ServiceUrl, ClientName = r.ClientName, LogoImage = r.LogoUrl,
            PODAPIUrl = r.PodApiUrl, GoogleDrivePODUrl = r.GoogleDrivePodUrl, LetestApkVersion = r.LatestAppVersion,
            IsForceUpdate = r.ForceUpdate, Message = "Response Success", Issaved = true,
        };
    }
}
