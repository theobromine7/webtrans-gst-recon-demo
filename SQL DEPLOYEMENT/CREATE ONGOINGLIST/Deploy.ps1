param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,

    [Parameter(Mandatory = $true)]
    [ValidateSet("TABLE","PROC","INSERT","COMMON")]
    [string]$Type
)

# ===== LOAD CONFIG (ROBUST) =====
$config = @{}

Get-Content ".\dbking.cfg" | ForEach-Object {
    if ($_ -match "=") {
        $parts = $_ -split "=",2
        $key = $parts[0].Trim()
        $value = $parts[1].Trim()
        $config[$key] = $value
    }
}

# ===== VALIDATE CONFIG =====
if (-not $config["sql_server"] -or 
    -not $config["sql_database"] -or 
    -not $config["sql_user"] -or 
    -not $config["sql_usr_password"]) {

    Write-Host "ERROR: Missing database configuration in dbking.cfg"
    exit
}

$server = $config["sql_server"]
$db     = $config["sql_database"]
$user   = $config["sql_user"]
$pass   = $config["sql_usr_password"]

# ===== DEBUG =====
Write-Host "User: $user"
Write-Host "Password length:" ($pass.Length)

# ===== LOG FILES =====
$logDir = ".\logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

$execLog = "$logDir\execution.log"
$failLog = "$logDir\failed.log"
$summary = "$logDir\summary.lst"

Remove-Item $execLog,$failLog,$summary -ErrorAction Ignore

# ===== REMOVE COMMENTS =====
function Clean-Sql($text) {
    $text = [regex]::Replace($text, "/\*.*?\*/", "", "Singleline")
    $text = [regex]::Replace($text, "--.*?$", "", "Multiline")
    return $text
}

# ===== EXECUTE SQL =====
function Execute-Sql($file) {

    $tmp = [System.IO.Path]::GetTempFileName() + ".sql"

    try {
        # ===== READ FILE EXACTLY (NO MODIFICATION) =====
        $content = Get-Content $file -Raw

        # ===== ENSURE FILE ENDS CLEANLY =====
        $content = $content.Trim()

        # ===== ADD FINAL GO ONLY IF MISSING =====
        if ($content -notmatch "(?im)^\s*GO\s*$") {
            $content += "`r`nGO`r`n"
        }

        # ===== WRITE SAFE SCRIPT =====
        "SET QUOTED_IDENTIFIER ON`r`nGO`r`n" | Out-File $tmp -Encoding UTF8
        $content | Out-File $tmp -Append -Encoding UTF8

        # ===== EXECUTE =====
        $output = & sqlcmd -S $server -U $user -P "$pass" -d $db -i $tmp 2>&1
        $exitCode = $LASTEXITCODE

        # ===== ERROR CHECK =====
        $hasError = $false

        if ($exitCode -ne 0) { $hasError = $true }
        if ($output -match "(?i)error|msg \d+") { $hasError = $true }

        if ($hasError) {
            $code = 1
        } else {
            $code = 0
        }

        return @{ Code = $code; Output = $output }
    }
    finally {
        if (Test-Path $tmp) {
            Remove-Item $tmp -Force
        }
    }
}

# ===== SCAN FILES =====
Write-Host "Scanning for $Type scripts..."

$allFiles = Get-ChildItem $RootPath -Recurse -Filter *.sql

$tableFiles = @()
$sequenceFiles = @()
$otherFiles = @()

foreach ($file in $allFiles) {

    try {
        $content = Get-Content $file.FullName -Raw
        $clean = Clean-Sql $content

        if ($Type -eq "COMMON") {
            $otherFiles += $file.FullName
        }
        elseif ($Type -eq "TABLE") {

            if ($clean -match "(?i)rwf_sp_create_seq_for_table") {
                $sequenceFiles += $file.FullName
            }
            elseif ($clean -match "(?i)create\s+table|alter\s+table") {
                $tableFiles += $file.FullName
            }
        }
        elseif ($Type -eq "PROC") {

            if ($clean -match "(?i)create\s+procedure|alter\s+procedure|drop\s+procedure") {
                $otherFiles += $file.FullName
            }
        }
        elseif ($Type -eq "INSERT") {

            if ($clean -match "(?i)insert\s+into") {
                $otherFiles += $file.FullName
            }
        }
    }
    catch {
        Write-Host "Error reading: $($file.FullName)"
    }
}

# ===== FINAL ORDER =====
if ($Type -eq "TABLE") {
    $filtered = $tableFiles + $sequenceFiles
}
else {
    $filtered = $otherFiles
}

# Sort for consistent execution
$filtered = $filtered | Sort-Object

#$filtered = $filtered | Sort-Object -Unique

# ===== INFO =====
Write-Host "Total matched: $($filtered.Count)"

if ($Type -eq "TABLE") {
    Write-Host "Table scripts count: $($tableFiles.Count)"
    Write-Host "Sequence scripts count: $($sequenceFiles.Count)"
}

# ===== EXECUTION =====
$executed = @()
$failed = @()

foreach ($file in $filtered) {

    Write-Host "Executing: $file"
    Add-Content $execLog "Executing: $file"

    $res = Execute-Sql $file

    if ($res.Code -ne 0) {

        Add-Content $failLog "FAILED: $file"
        Add-Content $failLog $res.Output
        $failed += $file
    }
    else {
        $executed += $file
    }
}

# ===== RETRY LOGIC =====
$maxRetry = 3

for ($i=1; $i -le $maxRetry; $i++) {

    if ($failed.Count -eq 0) { break }

    Write-Host "Retry attempt $i..."

    $retryList = $failed
    $failed = @()

    foreach ($file in $retryList) {

        Write-Host "Retrying: $file"
        Add-Content $execLog "Retrying: $file"

        $res = Execute-Sql $file

        if ($res.Code -ne 0) {

            Add-Content $failLog "FAILED AGAIN: $file"
            Add-Content $failLog $res.Output

            if ($res.Output -match "Invalid column name") {
                Add-Content $failLog "COLUMN ERROR DETECTED in $file"
            }

            $failed += $file
        }
        else {
            $executed += $file
        }
    }
}

# ===== SUMMARY =====
$summaryText = @"
=========================
DEPLOYMENT SUMMARY
=========================
Type           : $Type
Total Scripts  : $($filtered.Count)
Success        : $($executed.Count)
Failed         : $($failed.Count)
=========================
"@

$summaryText | Out-File $summary

Write-Host $summaryText

if ($failed.Count -gt 0) {
    Write-Host "Failed scripts:"
    $failed | ForEach-Object { Write-Host $_ }
}