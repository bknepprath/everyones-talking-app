Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "== Everyone's Talking: Setup Firebase ==" -ForegroundColor Cyan

function Require-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing required command: $name. Install it and ensure it's on PATH."
  }
}

Require-Command flutter
Require-Command dart

Write-Host "`nThis step requires you to already have a Firebase project created." -ForegroundColor Yellow
Write-Host "1) Enable Anonymous Auth" -ForegroundColor Yellow
Write-Host "2) Create Firestore Database" -ForegroundColor Yellow
Write-Host "3) Add Android + iOS apps and download config files" -ForegroundColor Yellow
Write-Host "" -ForegroundColor Yellow

Write-Host "Now generating FlutterFire config (lib/firebase_options.dart)..." -ForegroundColor Yellow

dart pub global activate flutterfire_cli
flutterfire configure

Write-Host "`nDone. Next: scripts\02_deploy_backend.ps1" -ForegroundColor Green

