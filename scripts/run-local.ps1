$ErrorActionPreference = "Stop"

# Always run from the repository root so SQLite uses .\data\f13.db.
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host ""
Write-Host "============================================" -ForegroundColor White
Write-Host "        FRIDAY LOCAL SERVER - KLAY" -ForegroundColor White
Write-Host "============================================" -ForegroundColor White
Write-Host ""

if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
    Write-Host "Rust/Cargo is not installed." -ForegroundColor Red
    Write-Host "Install Rust from: https://rustup.rs/"
    Write-Host "Then close and reopen PowerShell and run START-FRIDAY.bat again."
    Read-Host "Press Enter to close"
    exit 1
}

New-Item -ItemType Directory -Force -Path ".\data" | Out-Null

# Safe local defaults: the API and TCP listener are only reachable from this PC.
$env:HOST = "127.0.0.1"
$env:PORT = "8080"
$env:TCP_HOST = "127.0.0.1"
$env:TCP_PORT = "9000"
$env:DATABASE_URL = "sqlite://./data/f13.db"
$env:PUBLIC_URL = "http://127.0.0.1:8080"

Write-Host "API:      http://127.0.0.1:8080" -ForegroundColor Cyan
Write-Host "Health:   http://127.0.0.1:8080/health" -ForegroundColor Cyan
Write-Host "TCP:      127.0.0.1:9000" -ForegroundColor Cyan
Write-Host "Database: .\data\f13.db" -ForegroundColor Cyan
Write-Host ""
Write-Host "Building and starting Friday locally. First build may take a few minutes." -ForegroundColor Yellow
Write-Host "Keep this window open while the server is running. Press Ctrl+C to stop." -ForegroundColor Yellow
Write-Host ""

$localExe = Join-Path (Get-Location) "target\release\ccl-server.exe"
if (Test-Path $localExe) {
    Write-Host "Starting packaged Windows executable..." -ForegroundColor Green
    & $localExe
} else {
    Write-Host "No packaged executable found; building with Cargo..." -ForegroundColor Yellow
    cargo run --release --bin ccl-server
}
$exitCode = $LASTEXITCODE

if ($exitCode -ne 0) {
    Write-Host ""
    Write-Host "Friday stopped with exit code $exitCode." -ForegroundColor Red
    Read-Host "Press Enter to close"
}
exit $exitCode
