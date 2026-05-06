[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ConnectString,

    [Parameter(Mandatory = $true)]
    [string]$DirectoryObject,

    [Parameter(Mandatory = $true)]
    [string]$DumpFile,

    [Parameter(Mandatory = $true)]
    [string]$Schema,

    [string]$LogFile = "restore_datapump.log",
    [string]$RemapSchema
)

$arguments = @(
    $ConnectString,
    "schemas=$Schema",
    "directory=$DirectoryObject",
    "dumpfile=$DumpFile",
    "logfile=$LogFile",
    "table_exists_action=replace"
)

if ($RemapSchema) {
    $arguments += "remap_schema=$Schema`:$RemapSchema"
}

& impdp @arguments
if ($LASTEXITCODE -ne 0) {
    throw "Oracle Data Pump import failed with exit code $LASTEXITCODE"
}

Write-Host "Oracle Data Pump import completed. Check log: $LogFile"

