[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile,

    [Parameter(Mandatory = $true)]
    [string]$DatabaseName,

    [string]$HostName = "localhost",
    [int]$Port = 5432,
    [string]$Username = "postgres",
    [switch]$SkipDrop
)

if (-not (Test-Path -LiteralPath $BackupFile)) {
    throw "Backup file not found: $BackupFile"
}

$backupPath = (Resolve-Path -LiteralPath $BackupFile).Path
$extension = [System.IO.Path]::GetExtension($backupPath).ToLowerInvariant()

if (-not $SkipDrop) {
    & dropdb --host=$HostName --port=$Port --username=$Username --if-exists $DatabaseName
    if ($LASTEXITCODE -ne 0) { throw "dropdb failed with exit code $LASTEXITCODE" }
}

& createdb --host=$HostName --port=$Port --username=$Username $DatabaseName
if ($LASTEXITCODE -ne 0) { throw "createdb failed with exit code $LASTEXITCODE" }

if ($extension -eq ".sql") {
    & psql --host=$HostName --port=$Port --username=$Username --dbname=$DatabaseName --file=$backupPath --set ON_ERROR_STOP=on
}
else {
    & pg_restore --host=$HostName --port=$Port --username=$Username --dbname=$DatabaseName --verbose --clean --if-exists $backupPath
}

if ($LASTEXITCODE -ne 0) {
    throw "PostgreSQL restore failed with exit code $LASTEXITCODE"
}

& psql --host=$HostName --port=$Port --username=$Username --dbname=$DatabaseName --command="SELECT current_database(), now();"

