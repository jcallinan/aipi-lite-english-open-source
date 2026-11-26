# Dump the full 16 MB flash plus the factory NVS partition before flashing anything.
# Usage: scripts\backup.ps1 COM5
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Port
)
$ErrorActionPreference = 'Stop'

$Out = Join-Path (Split-Path -Parent $PSScriptRoot) 'backups'
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
New-Item -ItemType Directory -Force -Path $Out | Out-Null

# Use esptool from PATH if present, otherwise fall back to "python -m esptool".
function Invoke-Esptool {
    if (Get-Command esptool -ErrorAction SilentlyContinue) {
        & esptool @args
    } else {
        & python -m esptool @args
    }
    if ($LASTEXITCODE -ne 0) { throw "esptool failed with exit code $LASTEXITCODE" }
}

# Whole chip. This is the file you restore from.
Invoke-Esptool --chip esp32s3 -p $Port -b 921600 read_flash 0x0 0x1000000 (Join-Path $Out "aipi-stock-$Stamp.bin")
# NVS only (0x9000, 16 KB): the device identity the vendor cloud checks.
Invoke-Esptool --chip esp32s3 -p $Port read_flash 0x9000 0x4000 (Join-Path $Out "aipi-nvs-$Stamp.bin")

Write-Host "Saved to $Out. These files contain your Wi-Fi password in cleartext; keep them private."
