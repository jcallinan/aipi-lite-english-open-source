# Write a merged XiaoZhi image at offset 0. This overwrites the stock firmware and NVS.
# Usage: scripts\flash.ps1 COM5 path\to\merged-binary.bin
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

$Backups = Join-Path (Split-Path -Parent $PSScriptRoot) 'backups'

if (-not (Test-Path -LiteralPath $Bin -PathType Leaf)) {
    throw "Firmware file not found: $Bin"
}
if (-not (Get-ChildItem -Path $Backups -Filter 'aipi-stock-*.bin' -ErrorAction SilentlyContinue)) {
    Write-Error "No backup found in $Backups. Run scripts\backup.ps1 first."
    exit 1
}

Invoke-Esptool --chip esp32s3 -p $Port -b 921600 write_flash 0x0 $Bin
