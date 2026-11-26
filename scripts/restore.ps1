# Put the stock firmware back from a full-flash backup.
# Usage: scripts\restore.ps1 COM5 backups\aipi-stock-YYYYMMDD-HHMMSS.bin
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Port,
    [Parameter(Mandatory = $true, Position = 1)][string]$Bin
)
$ErrorActionPreference = 'Stop'

# Use esptool from PATH if present, otherwise fall back to "python -m esptool".
function Invoke-Esptool {
    if (Get-Command esptool -ErrorAction SilentlyContinue) {
        & esptool @args
    } else {
        & python -m esptool @args
    }
    if ($LASTEXITCODE -ne 0) { throw "esptool failed with exit code $LASTEXITCODE" }
}

if (-not (Test-Path -LiteralPath $Bin -PathType Leaf)) {
    throw "Backup file not found: $Bin"
}
$Size = (Get-Item -LiteralPath $Bin).Length
if ($Size -ne 16777216) {
    Write-Error "Expected a 16 MB (16777216 byte) full-flash backup, got $Size bytes."
    exit 1
}

Invoke-Esptool --chip esp32s3 -p $Port -b 921600 write_flash 0x0 $Bin
