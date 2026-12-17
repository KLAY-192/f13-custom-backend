$ErrorActionPreference = "Stop"

# Resolve the install root from this script, not the current terminal directory.
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $root

Write-Host ""
Write-Host "============================================" -ForegroundColor White
Write-Host "        FRIDAY LOCAL SERVER - KLAY" -ForegroundColor White
Write-Host "============================================" -ForegroundColor White
Write-Host ""

New-Item -ItemType Directory -Force -Path (Join-Path $root "data") | Out-Null

# Keep the service private to this PC by default.
$env:HOST = "127.0.0.1"
$env:PORT = "8080"
$env:TCP_HOST = "127.0.0.1"
$env:TCP_PORT = "9000"
$env:DATABASE_URL = "sqlite://./data/f13.db"
$env:PUBLIC_URL = "http://127.0.0.1:8080"

Write-Host "API:      http://127.0.0.1:8080" -ForegroundColor Cyan
Write-Host "Health:   http://127.0.0.1:8080/health" -ForegroundColor Cyan
Write-Host "TCP:      127.0.0.1:9000" -ForegroundColor Cyan
Write-Host "Database: $root\data\f13.db" -ForegroundColor Cyan
Write-Host ""

# The CI artifact places ccl-server.exe in the package root.
$packagedExe = Join-Path $root "ccl-server.exe"
$releaseExe = Join-Path $root "target\release\ccl-server.exe"

if (Test-Path $packagedExe) {
    Write-Host "Starting packaged Windows executable..." -ForegroundColor Green
    & $packagedExe
    $exitCode = $LASTEXITCODE
} elseif (Test-Path $releaseExe) {
    Write-Host "Starting local release executable..." -ForegroundColor Green
    & $releaseExe
    $exitCode = $LASTEXITCODE
} elseif (Get-Command cargo -ErrorAction SilentlyContinue) {
    if (-not (Test-Path (Join-Path $root "Cargo.toml"))) {
        throw "Cargo.toml is missing. Download the source ZIP or the complete Friday-Local-Windows artifact."
    }
    Write-Host "No executable found; building from source with Cargo..." -ForegroundColor Yellow
    cargo run --release --bin ccl-server
    $exitCode = $LASTEXITCODE
} else {
    Write-Host "Friday executable is missing, and Rust/Cargo is not installed." -ForegroundColor Red
    Write-Host "Download the latest successful Friday-Local-Windows artifact from GitHub Actions."
    Read-Host "Press Enter to close"
    exit 1
}

if ($exitCode -ne 0) {
    Write-Host ""
    Write-Host "Friday stopped with exit code $exitCode." -ForegroundColor Red
    Read-Host "Press Enter to close"
}
exit $exitCode
