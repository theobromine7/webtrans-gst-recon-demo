using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

/// <summary>
/// Local-only stand-in for the registry, fed from configuration (Registry:DemoRows). Selected only
/// when Registry:Provider is "Demo" (appsettings.Demo.json); never use it in production.
/// </summary>
public sealed class DemoRegistrationRepository : IRegistrationRepository
{
    private readonly Dictionary<string, RegistrationRecord> _rows;

    public DemoRegistrationRepository(IEnumerable<RegistrationRecord> rows) =>
        _rows = rows.Where(r => r.ClientCode is not null)
                    .ToDictionary(r => r.ClientCode!, StringComparer.OrdinalIgnoreCase);

    public Task<RegistrationRecord?> FindAsync(string code, CancellationToken ct) =>
        Task.FromResult(_rows.TryGetValue(code, out var row) ? row : null);
}
