Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "== Everyone's Talking: Deploy backend ==" -ForegroundColor Cyan

function Require-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Missing required command: $name. Install it and ensure it's on PATH."
  }
}

Require-Command node
Require-Command npm
Require-Command firebase

Write-Host "`nInstalling Functions dependencies..." -ForegroundColor Yellow
Push-Location ".\functions"
npm i
npm run build
Pop-Location

Write-Host "`nDeploying Firestore rules + Functions..." -ForegroundColor Yellow
firebase deploy --only firestore:rules,functions

Write-Host "`nDone. Next: scripts\03_build_apk.ps1" -ForegroundColor Green

