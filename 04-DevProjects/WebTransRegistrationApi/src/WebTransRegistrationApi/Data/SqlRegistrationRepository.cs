using System.Data;
using System.Data.Common;
using Microsoft.Data.SqlClient;
using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

/// <summary>
/// Reads the registry through the existing Sp_GetCompanyUrl (@ClientCode). One connection per
/// request. Column names are the ones the old ClientController reads; values are read
/// type-agnostically and NULL-safe (the old Convert.ToBoolean(reader["ForceUpdate"]) threw on NULL).
/// </summary>
public sealed class SqlRegistrationRepository : IRegistrationRepository
{
    private readonly string _connectionString;
    private readonly int _commandTimeoutSeconds;

    public SqlRegistrationRepository(string connectionString, int commandTimeoutSeconds = 5)
    {
        _connectionString = connectionString;
        _commandTimeoutSeconds = commandTimeoutSeconds;
    }

    public async Task<RegistrationRecord?> FindAsync(string code, CancellationToken ct)
    {
        await using var connection = new SqlConnection(_connectionString);
        await using var command = connection.CreateCommand();
        command.CommandText = "Sp_GetCompanyUrl";
        command.CommandType = CommandType.StoredProcedure;
        command.CommandTimeout = _commandTimeoutSeconds;
        command.Parameters.Add(new SqlParameter("@ClientCode", SqlDbType.VarChar, 64) { Value = code });

        await connection.OpenAsync(ct);
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleResult | CommandBehavior.SingleRow, ct);
        return await reader.ReadAsync(ct) ? Map(reader) : null;
    }

    /// <summary>Maps the current row. A missing column or a NULL becomes null (false for the flag).</summary>
    public static RegistrationRecord Map(DbDataReader reader) => new(
        Text(reader, "ClientCode"),
        Text(reader, "ClientName"),
        Text(reader, "ServiceUrl"),
        Text(reader, "LogoImage"),
        Text(reader, "PodUrl"),
        Text(reader, "GAPI_PodUrl"),
        Text(reader, "AppVersion"),
        Flag(reader, "ForceUpdate"),
        Text(reader, "IconUrl"));

    private static object? Value(DbDataReader reader, string column)
    {
        for (var i = 0; i < reader.FieldCount; i++)
        {
            if (!string.Equals(reader.GetName(i), column, StringComparison.OrdinalIgnoreCase)) continue;
            return reader.IsDBNull(i) ? null : reader.GetValue(i);
        }
        return null;
    }

    private static string? Text(DbDataReader reader, string column)
    {
        var text = Convert.ToString(Value(reader, column), System.Globalization.CultureInfo.InvariantCulture)?.Trim();
        return string.IsNullOrEmpty(text) ? null : text;
    }

    private static bool Flag(DbDataReader reader, string column) => Value(reader, column) switch
    {
        null => false,
        bool b => b,
        string s => s.Trim() is "1" || s.Trim().Equals("true", StringComparison.OrdinalIgnoreCase) || s.Trim().Equals("Y", StringComparison.OrdinalIgnoreCase),
        var n when n is IConvertible c => SafeNonZero(c),
        _ => false,
    };

    private static bool SafeNonZero(IConvertible value)
    {
        try { return Convert.ToDecimal(value, System.Globalization.CultureInfo.InvariantCulture) != 0; }
        catch (Exception ex) when (ex is FormatException or InvalidCastException or OverflowException) { return false; }
    }
}
