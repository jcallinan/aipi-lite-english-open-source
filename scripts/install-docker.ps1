# Install Docker Desktop (WSL2 backend) on Windows 10/11 and check it is usable.
# Usage:
#   scripts\install-docker.ps1               check prerequisites, install if missing, verify
#   scripts\install-docker.ps1 -CheckOnly    only report status, change nothing
# Installing prompts for administrator approval (UAC) and may need a restart.
param(
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Warn2($msg){ Write-Host "    !!  $msg" -ForegroundColor Yellow }

function Find-Docker {
    $cmd = Get-Command docker -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $p = Join-Path $env:ProgramFiles 'Docker\Docker\resources\bin\docker.exe'
    if (Test-Path $p) { return $p }
    return $null
}

# 1. Windows build (WSL2 needs Windows 10 2004+ / build 19041+, or Windows 11)
Write-Step 'Checking Windows version'
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 19041) { throw "Windows build $build is too old for WSL2 (need 19041 or newer)." }
Write-Ok "build $build"

# 2. WSL2
Write-Step 'Checking WSL2'
$wslOk = $false
if (Get-Command wsl -ErrorAction SilentlyContinue) {
    $wslOut = (& wsl --status 2>&1 | Out-String) -replace "`0", ''
    if ($LASTEXITCODE -eq 0 -and $wslOut -match 'Default Version:\s*2') { $wslOk = $true }
}
if ($wslOk) {
    Write-Ok 'WSL is installed and defaults to version 2'
} else {
    Write-Warn2 'WSL2 not detected. Install it from an Administrator PowerShell: wsl --install, then restart.'
    if (-not $CheckOnly) { throw 'Install WSL2 first, restart, then re-run this script.' }
}

# 3. Docker already there?
Write-Step 'Checking for Docker'
$docker = Find-Docker
if ($docker) {
    Write-Ok "found $docker"
} elseif ($CheckOnly) {
    Write-Warn2 'Docker is not installed.'
} else {
    # 4. Install with winget
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'winget not found. Install "App Installer" from the Microsoft Store, or download Docker Desktop from https://www.docker.com/products/docker-desktop'
    }
    Write-Step 'Installing Docker Desktop with winget (approve the UAC prompt)'
    & winget install --id Docker.DockerDesktop -e --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "winget exited with code $LASTEXITCODE" }
    Write-Ok 'installed'
    $docker = Find-Docker
}

if ($CheckOnly) { exit 0 }

# 5. Verify
Write-Step 'Verifying'
if (-not $docker) {
    Write-Warn2 'Docker was installed but is not on PATH in this window. Restart the computer (or sign out and in), then re-run this script.'
    exit 0
}
& $docker --version
& $docker info *> $null
if ($LASTEXITCODE -eq 0) {
    Write-Ok 'Docker engine is running'
    & $docker compose version
} else {
    Write-Warn2 'The Docker engine is not running yet.'
    Write-Host @'

Next:
  1. Start "Docker Desktop" from the Start menu and accept the license terms
     (signing in is optional).
  2. Wait for the whale icon to say "Engine running".
  3. If it complains about the docker-users group, sign out and back in
     (or restart), then start it again.
  4. Re-run this script to confirm.
'@
}
