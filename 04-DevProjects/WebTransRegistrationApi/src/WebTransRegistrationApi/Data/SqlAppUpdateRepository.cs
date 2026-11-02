using System.Data;
using Microsoft.Data.SqlClient;
using WebTransRegistrationApi.Models;

namespace WebTransRegistrationApi.Data;

/// <summary>Calls Sp_App_CheckUpdate (sql/002_app_update_versions.sql). One connection per request.</summary>
public sealed class SqlAppUpdateRepository : IAppUpdateRepository
{
    private readonly string _connectionString;
    private readonly int _commandTimeoutSeconds;

    public SqlAppUpdateRepository(string connectionString, int commandTimeoutSeconds = 5)
    {
        _connectionString = connectionString;
        _commandTimeoutSeconds = commandTimeoutSeconds;
    }

    public async Task<AppReleaseInfo?> CheckAsync(string code, Guid installId, int versionCode, string? versionName, CancellationToken ct)
    {
        await using var connection = new SqlConnection(_connectionString);
        await using var command = connection.CreateCommand();
        command.CommandText = "Sp_App_CheckUpdate";
        command.CommandType = CommandType.StoredProcedure;
        command.CommandTimeout = _commandTimeoutSeconds;
        command.Parameters.Add(new SqlParameter("@ClientCode", SqlDbType.VarChar, 64) { Value = code });
        command.Parameters.Add(new SqlParameter("@InstallId", SqlDbType.UniqueIdentifier) { Value = installId });
        command.Parameters.Add(new SqlParameter("@VersionCode", SqlDbType.Int) { Value = versionCode });
        command.Parameters.Add(new SqlParameter("@VersionName", SqlDbType.VarChar, 20) { Value = (object?)versionName ?? DBNull.Value });

        await connection.OpenAsync(ct);
        await using var reader = await command.ExecuteReaderAsync(CommandBehavior.SingleRow, ct);
        if (!await reader.ReadAsync(ct)) return null;
        return new AppReleaseInfo(
            Int(reader, "LatestVersionCode"), Text(reader, "LatestVersionName"), Text(reader, "LatestUpdateType"),
            Text(reader, "LatestReleaseNotes"), Int(reader, "MinRequiredVersionCode"), Text(reader, "MinRequiredVersionName"),
            Text(reader, "MajorReleaseNotes"));
    }

    private static int? Int(SqlDataReader reader, string column)
    {
        var i = reader.GetOrdinal(column);
        return reader.IsDBNull(i) ? null : Convert.ToInt32(reader.GetValue(i), System.Globalization.CultureInfo.InvariantCulture);
    }

    private static string? Text(SqlDataReader reader, string column)
    {
        var i = reader.GetOrdinal(column);
        var text = reader.IsDBNull(i) ? null : Convert.ToString(reader.GetValue(i), System.Globalization.CultureInfo.InvariantCulture)?.Trim();
        return string.IsNullOrEmpty(text) ? null : text;
    }
}
