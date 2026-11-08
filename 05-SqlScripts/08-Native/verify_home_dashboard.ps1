# Read-only dev reconciliation. No deploy, writes, indexes or record changes.
$ErrorActionPreference = 'Stop'
$repository = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../..'))
$settings = Get-Content (Join-Path $repository '04-DevProjects/LogisticsUI/appsettings.json') -Raw | ConvertFrom-Json
$builder = New-Object System.Data.SqlClient.SqlConnectionStringBuilder($settings.Webtrans_Main_MSSQL_Conn)
$builder['Initial Catalog'] = 'Webtrans_NG_CTS'
$db = New-Object System.Data.SqlClient.SqlConnection($builder.ConnectionString)
$db.Open()
try {
    if ($db.Database -ne 'Webtrans_NG_CTS') { throw 'Unexpected database' }
    $clock = $db.CreateCommand()
    $clock.CommandText = 'SELECT CONVERT(date,GETDATE())'
    $today = [datetime]$clock.ExecuteScalar()
    foreach ($branch in @(268436362, 268436206, 2147483647)) {
        foreach ($range in @('TODAY', '7_DAYS', 'MONTH')) {
            $from = $today
            $to = $today.AddDays(1)
            if ($range -eq '7_DAYS') { $from = $today.AddDays(-6) }
            if ($range -eq 'MONTH') { $from = $today.AddDays(1-$today.Day); $to = $from.AddMonths(1) }
            $cmd = $db.CreateCommand()
            $cmd.CommandText = 'EXEC dbo.lgt_sp_home_dashboard @BranchCode=@b, @Range=@r'
            [void]$cmd.Parameters.AddWithValue('@b', $branch)
            [void]$cmd.Parameters.AddWithValue('@r', $range)
            $sets = New-Object System.Data.DataSet
            $adapter = New-Object System.Data.SqlClient.SqlDataAdapter($cmd)
            [void]$adapter.Fill($sets)
            if ($sets.Tables.Count -ne 6) { throw 'Expected six packets' }
            $cmd = $db.CreateCommand()
            $cmd.CommandText = Get-Content (Join-Path $PSScriptRoot 'reconcile_lgt_sp_home_dashboard.sql') -Raw
            [void]$cmd.Parameters.AddWithValue('@BranchCode', $branch)
            [void]$cmd.Parameters.AddWithValue('@From', $from)
            [void]$cmd.Parameters.AddWithValue('@To', $to)
            $direct = New-Object System.Data.DataTable
            $direct.Load($cmd.ExecuteReader())
            foreach ($metric in @('ActiveCn','PendingPod','Dispatches','InTransit','Bookings')) {
                $actual = if ($metric -eq 'Bookings') {
                    ($sets.Tables[1].Rows | Measure-Object -Property Count -Sum).Sum
                } elseif ($metric -eq 'InTransit') { $sets.Tables[2].Rows[0][$metric]
                } else { $sets.Tables[0].Rows[0][$metric] }
                $expected = $direct.Rows[0][$metric]
                $passed = [long]$actual -eq [long]$expected
                [pscustomobject]@{Branch=$branch; Range=$range; Metric=$metric; Procedure=$actual; Direct=$expected; Pass=$passed}
                if (-not $passed) { throw "Reconciliation failed for $metric" }
            }
            if ($sets.Tables[0].Rows[0].PendingPod -ne $sets.Tables[2].Rows[0].PendingPod) { throw 'POD KPI/chart mismatch' }
            if ($sets.Tables[1].Rows.Count -ne ($to-$from).Days) { throw 'Calendar has gaps' }
            if ($sets.Tables[5].Rows.Count -ne 11) { throw 'Operations module packet contains missing or removed modules' }
        }
    }
} finally { $db.Close() }
