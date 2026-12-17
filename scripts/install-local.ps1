$ErrorActionPreference = "Stop"
$source = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

Write-Host ""
Write-Host "============================================" -ForegroundColor White
Write-Host "          FRIDAY LOCAL INSTALLER" -ForegroundColor White
Write-Host "============================================" -ForegroundColor White
Write-Host ""
Write-Host "Available drives:" -ForegroundColor Cyan

$drives = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Where-Object { $_.DeviceID -match "^[A-Z]:$" }

foreach ($drive in $drives) {
    $freeGb = [math]::Round($drive.FreeSpace / 1GB, 1)
    $sizeGb = [math]::Round($drive.Size / 1GB, 1)
    Write-Host ("  {0}\  -  {1} GB free of {2} GB" -f $drive.DeviceID, $freeGb, $sizeGb)
}

Write-Host ""
$choice = (Read-Host "Choose drive letter (example: D)").Trim().TrimEnd(":").ToUpperInvariant()
if ($choice -notmatch "^[A-Z]$") {
    throw "Invalid drive letter."
}

$selectedDrive = $choice + ":"
if (-not ($drives | Where-Object { $_.DeviceID -eq $selectedDrive })) {
    throw "Drive $selectedDrive is not available."
}

$defaultFolder = Join-Path ($selectedDrive + "\") "Friday"
$folderInput = Read-Host "Install folder [$defaultFolder]"
if ([string]::IsNullOrWhiteSpace($folderInput)) {
    $destination = $defaultFolder
} else {
    $destination = [Environment]::ExpandEnvironmentVariables($folderInput.Trim().Trim('"'))
    if (-not [System.IO.Path]::IsPathRooted($destination)) {
        throw "Enter a full path such as D:\Games\Friday."
    }
}

$destination = [System.IO.Path]::GetFullPath($destination)
if ($destination.Equals($source, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "The install folder cannot be the extracted source folder."
}

Write-Host ""
Write-Host "Installing Friday to: $destination" -ForegroundColor Green
New-Item -ItemType Directory -Force -Path $destination | Out-Null

& robocopy $source $destination /E /XD ".git" "target" "data" /XF "*.db" "*.db-shm" "*.db-wal" /R:2 /W:2
$copyCode = $LASTEXITCODE
if ($copyCode -ge 8) {
    throw "File copy failed. Robocopy exit code: $copyCode"
}

New-Item -ItemType Directory -Force -Path (Join-Path $destination "data") | Out-Null

Write-Host ""
Write-Host "Friday installed at: $destination" -ForegroundColor Green
Write-Host "Starting Friday from the selected drive..." -ForegroundColor Cyan
Write-Host ""

$launcher = Join-Path $destination "scripts\run-local.ps1"
if (-not (Test-Path $launcher)) {
    throw "The local launcher was not found in the installation folder."
}

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $launcher
exit $LASTEXITCODE
