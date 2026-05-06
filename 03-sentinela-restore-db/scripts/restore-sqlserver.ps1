[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile,

    [string]$ServerInstance = "localhost",
    [string]$DatabaseName = "HubDadosRestore",
    [switch]$UseSqlLogin,
    [string]$Username,
    [string]$Password,
    [string]$LogicalDataName,
    [string]$LogicalLogName,
    [string]$DataFile,
    [string]$LogFile
)

function Escape-SqlLiteral {
    param([string]$Value)
    return $Value.Replace("'", "''")
}

function Quote-SqlName {
    param([string]$Name)
    return "[" + $Name.Replace("]", "]]") + "]"
}

if (-not (Test-Path -LiteralPath $BackupFile)) {
    throw "Backup file not found: $BackupFile"
}

$backupPath = Escape-SqlLiteral((Resolve-Path -LiteralPath $BackupFile).Path)
$databaseSqlName = Quote-SqlName $DatabaseName
$options = "REPLACE, RECOVERY, STATS = 10"

if ($LogicalDataName -and $LogicalLogName -and $DataFile -and $LogFile) {
    $options = $options + ", MOVE N'$(Escape-SqlLiteral $LogicalDataName)' TO N'$(Escape-SqlLiteral $DataFile)'"
    $options = $options + ", MOVE N'$(Escape-SqlLiteral $LogicalLogName)' TO N'$(Escape-SqlLiteral $LogFile)'"
}

$restoreSql = @"
IF DB_ID(N'$(Escape-SqlLiteral $DatabaseName)') IS NOT NULL
BEGIN
    ALTER DATABASE $databaseSqlName SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
END;

RESTORE DATABASE $databaseSqlName
FROM DISK = N'$backupPath'
WITH $options;

ALTER DATABASE $databaseSqlName SET MULTI_USER;

SELECT
    DB_NAME() AS current_database,
    name AS restored_database,
    state_desc,
    recovery_model_desc
FROM sys.databases
WHERE name = N'$(Escape-SqlLiteral $DatabaseName)';
"@

$tempFile = New-TemporaryFile
try {
    Set-Content -LiteralPath $tempFile.FullName -Value $restoreSql -Encoding UTF8
    if ($UseSqlLogin) {
        if (-not $Username -or -not $Password) {
            throw "Username and Password are required when -UseSqlLogin is used."
        }
        & sqlcmd -S $ServerInstance -U $Username -P $Password -b -i $tempFile.FullName
    }
    else {
        & sqlcmd -S $ServerInstance -E -b -i $tempFile.FullName
    }
}
finally {
    Remove-Item -LiteralPath $tempFile.FullName -Force -ErrorAction SilentlyContinue
}
