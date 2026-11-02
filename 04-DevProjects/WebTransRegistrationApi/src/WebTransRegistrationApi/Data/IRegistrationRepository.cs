using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

public interface IRegistrationRepository
{
    /// <summary>Returns the registry row for the (already validated, trimmed) code, or null when unknown.</summary>
    Task<RegistrationRecord?> FindAsync(string code, CancellationToken ct);
}
