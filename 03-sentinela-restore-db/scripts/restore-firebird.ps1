[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile,

    [Parameter(Mandatory = $true)]
    [string]$DatabaseFile,

    [string]$Username = "SYSDBA",
    [string]$Password = "masterkey",
    [switch]$Replace
)

if (-not (Test-Path -LiteralPath $BackupFile)) {
    throw "Backup file not found: $BackupFile"
}

if ((Test-Path -LiteralPath $DatabaseFile) -and -not $Replace) {
    throw "Target database already exists. Use -Replace to overwrite: $DatabaseFile"
}

$mode = if ($Replace) { "-rep" } else { "-c" }

& gbak $mode -v -user $Username -password $Password $BackupFile $DatabaseFile
if ($LASTEXITCODE -ne 0) {
    throw "Firebird restore failed with exit code $LASTEXITCODE"
}

Write-Host "Firebird restore completed: $DatabaseFile"

