param(
  [string]$FridayRepo = (Split-Path -Parent $PSScriptRoot),
  [string]$DataDir = "C:\KLAY-SERVER\data"
)
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $DataDir | Out-Null

Write-Host "=== KLAY SERVER bootstrap ===" -ForegroundColor Cyan
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
  Write-Warning "Ollama is not installed or not on PATH. Install from https://ollama.com/download/windows"
} else {
  $ollama = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
  if (-not $ollama) { Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Minimized }
  Write-Host "Ollama launch requested."
}

if (-not (Get-Command cargo -ErrorAction SilentlyContinue)) {
  Write-Warning "Rust/Cargo is missing. Install Rust using https://rustup.rs then reopen PowerShell."
} elseif (Test-Path (Join-Path $FridayRepo "Cargo.toml")) {
  $env:HOST = "0.0.0.0"
  $env:PORT = "8080"
  $env:TCP_HOST = "0.0.0.0"
  $env:TCP_PORT = "9000"
  $env:DATABASE_URL = "sqlite:///$($DataDir.Replace('\','/'))/f13.db"
  $env:PUBLIC_URL = "http://localhost:4173"
  Write-Host "Starting Friday backend from $FridayRepo"
  Push-Location $FridayRepo
  try { cargo run --release --bin ccl-server } finally { Pop-Location }
} else {
  Write-Warning "Friday repository not found at $FridayRepo. Pass -FridayRepo with its local path."
}