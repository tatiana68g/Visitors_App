# Demarrer EVMS (SQLite par defaut)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
    Write-Host "-> Creation de l'environnement virtuel..." -ForegroundColor Yellow
    python -m venv .venv
    .\.venv\Scripts\python.exe -m pip install -r requirements.txt -q
}

if (-not (Test-Path ".\db.sqlite3")) {
    Write-Host "-> Initialisation base de donnees..." -ForegroundColor Yellow
    .\.venv\Scripts\python.exe manage.py migrate --noinput
    .\.venv\Scripts\python.exe manage.py seed_data
    .\.venv\Scripts\python.exe manage.py collectstatic --noinput
}

Write-Host ""
Write-Host "  EVMS : http://127.0.0.1:8000" -ForegroundColor Cyan
Write-Host "  Login : admin / admin123" -ForegroundColor Green
Write-Host ""

.\.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
