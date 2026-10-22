param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,

    [string]$OutputFile = "insert_files.txt"
)

# ===== Tables to search =====
$tables = @(
    "TBL_APP_CONFIG_VAR",
    "TBL_APP_LIST",
    "TBL_APP_LIST_ELM"
)

# ===== Build regex dynamically =====
# Handles:
# INSERT INTO table
# INSERT INTO dbo.table
# INSERT INTO [dbo].[table]
# Multiline & spacing variations
$tablePattern = ($tables -join "|")

$regex = "(?is)insert\s+into\s+(?:\[\w+\]\.)?(?:\w+\.)?\[?(?<table>$tablePattern)\]?(?!\w)"

# ===== Function: Remove comments =====
function Remove-SqlComments {
    param($text)

    # Remove block comments /* */
    $text = [regex]::Replace($text, "/\*.*?\*/", "", "Singleline")

    # Remove single-line comments --
    $text = [regex]::Replace($text, "--.*?$", "", "Multiline")

    return $text
}

# ===== Clear output =====
if (Test-Path $OutputFile) {
    Remove-Item $OutputFile
}

Write-Host "Scanning path: $RootPath"
Write-Host ""

$matchedFiles = @()

# ===== Scan all SQL files =====
Get-ChildItem -Path $RootPath -Recurse -Filter *.sql | ForEach-Object {

    try {
        $content = Get-Content $_.FullName -Raw

        # Remove comments
        $cleanContent = Remove-SqlComments $content

        # Match regex
        if ($cleanContent -match $regex) {

            $matchedFiles += $_.FullName
            Write-Host "FOUND:" $_.FullName
        }
    }
    catch {
        Write-Host "ERROR reading file:" $_.FullName
    }
}

# ===== Remove duplicates & write output =====
$matchedFiles = $matchedFiles | Sort-Object -Unique
$matchedFiles | Out-File $OutputFile

Write-Host ""
Write-Host "Done!"
Write-Host "Total matched files:" $matchedFiles.Count
Write-Host "Output file:" $OutputFile