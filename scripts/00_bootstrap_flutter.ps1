Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "== Everyone's Talking: Bootstrap Flutter ==" -ForegroundColor Cyan

function Require-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing required command: $name. Install it and ensure it's on PATH."
  }
}

Require-Command flutter

Write-Host "`nFlutter:" -ForegroundColor Yellow
flutter --version

if (-not (Test-Path ".\android") -or -not (Test-Path ".\ios")) {
  Write-Host "`nGenerating Flutter platform folders (android/ ios/ ...)..." -ForegroundColor Yellow
  flutter create .
} else {
  Write-Host "`nPlatform folders already exist. Skipping flutter create." -ForegroundColor Green
}

Write-Host "`nFetching Dart/Flutter deps..." -ForegroundColor Yellow
flutter pub get

Write-Host "`nDone. Next: scripts\01_setup_firebase.ps1" -ForegroundColor Green

