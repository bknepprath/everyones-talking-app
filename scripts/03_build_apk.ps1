Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "== Everyone's Talking: Build APK ==" -ForegroundColor Cyan

function Require-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing required command: $name. Install it and ensure it's on PATH."
  }
}

Require-Command flutter

Write-Host "`nFetching deps..." -ForegroundColor Yellow
flutter pub get

Write-Host "`nBuilding release APK..." -ForegroundColor Yellow
flutter build apk --release

$apk = ".\build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apk) {
  Write-Host "`nAPK built:" -ForegroundColor Green
  Write-Host $apk -ForegroundColor Green
  Write-Host "`nCopy it to your phone and install (allow unknown apps)." -ForegroundColor Green
} else {
  Write-Host "`nBuild finished, but APK not found at expected path:" -ForegroundColor Red
  Write-Host $apk -ForegroundColor Red
}

