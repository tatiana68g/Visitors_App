# EVMS - Configuration complète Windows + PostgreSQL
# Usage: .\setup.ps1 -DbPassword "VOTRE_MOT_DE_PASSE_POSTGRES"
param(
    [Parameter(Mandatory = $true)]
    [string]$DbPassword,

    [string]$DbName = "evms_db",
    [string]$DbUser = "postgres",
    [string]$DbHost = "localhost",
    [string]$DbPort = "5432"
)

$ErrorActionPreference = "Stop"
$ProjectRoot = $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  EVMS - Configuration complete" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan

# 1. PostgreSQL service
$pgService = "postgresql-x64-16"
$pgCtl = "C:\Program Files\PostgreSQL\16\bin\pg_ctl.exe"
$pgData = "C:\Program Files\PostgreSQL\16\data"
$psql = "C:\Program Files\PostgreSQL\16\bin\psql.exe"

if (Get-Service $pgService -ErrorAction SilentlyContinue) {
    if ((Get-Service $pgService).Status -ne "Running") {
        Write-Host "-> Demarrage du service PostgreSQL..." -ForegroundColor Yellow
        try { Start-Service $pgService } catch {
            Write-Host "   Service indisponible, demarrage via pg_ctl..." -ForegroundColor Yellow
            & $pgCtl -D $pgData -l "$pgData\log\evms-setup.log" start | Out-Null
        }
    }
} elseif (Test-Path $pgCtl) {
    & $pgCtl -D $pgData status 2>$null
    if ($LASTEXITCODE -ne 0) {
        & $pgCtl -D $pgData -l "$pgData\log\evms-setup.log" start | Out-Null
    }
}

Start-Sleep -Seconds 2

# 2. Test connexion
$env:PGPASSWORD = $DbPassword
$test = & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -tAc "SELECT 1;" 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERREUR: Connexion PostgreSQL echouee." -ForegroundColor Red
    Write-Host $test
    Write-Host "Verifiez le mot de passe defini lors de l'installation de PostgreSQL 16." -ForegroundColor Yellow
    exit 1
}
Write-Host "[OK] Connexion PostgreSQL reussie" -ForegroundColor Green

# 3. Creer la base si absente
$dbExists = & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$DbName';" 2>&1
if ($dbExists -ne "1") {
    Write-Host "-> Creation de la base $DbName..." -ForegroundColor Yellow
    & $psql -h $DbHost -p $DbPort -U $DbUser -d postgres -c "CREATE DATABASE $DbName ENCODING 'UTF8';" | Out-Null
}
Write-Host "[OK] Base $DbName prete" -ForegroundColor Green

# 4. Environnement virtuel Python
if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
    Write-Host "-> Creation de l'environnement virtuel..." -ForegroundColor Yellow
    python -m venv .venv
}
$python = ".\.venv\Scripts\python.exe"
& $python -m pip install --upgrade pip -q
& $python -m pip install -r requirements.txt -q
Write-Host "[OK] Dependances Python installees" -ForegroundColor Green

# 5. Fichier .env
$secretKey = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 50 | ForEach-Object { [char]$_ })
$envContent = @"
SECRET_KEY=$secretKey
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1
USE_SQLITE=False
DB_NAME=$DbName
DB_USER=$DbUser
DB_PASSWORD=$DbPassword
DB_HOST=$DbHost
DB_PORT=$DbPort
EMAIL_BACKEND=django.core.mail.backends.console.EmailBackend
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_HOST_USER=
EMAIL_HOST_PASSWORD=
DEFAULT_FROM_EMAIL=noreply@evms.com
QR_CODE_EXPIRY_HOURS=24
"@
Set-Content -Path ".\.env" -Value $envContent -Encoding UTF8
Write-Host "[OK] Fichier .env cree" -ForegroundColor Green

# 6. Dossiers media
$dirs = @(
    "media\qr_codes", "media\avatars", "media\visitors\photos", "media\visits\documents"
)
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

# 7. Django
Write-Host "-> Migrations Django..." -ForegroundColor Yellow
& $python manage.py makemigrations --noinput
& $python manage.py migrate --noinput
& $python manage.py collectstatic --noinput
& $python manage.py seed_data
& $python manage.py check

Write-Host ""
Write-Host "=============================================" -ForegroundColor Green
Write-Host "  Configuration terminee !" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Demarrer l'application :" -ForegroundColor White
Write-Host "    .\.venv\Scripts\activate" -ForegroundColor Gray
Write-Host "    python manage.py runserver" -ForegroundColor Gray
Write-Host ""
Write-Host "  URL : http://127.0.0.1:8000" -ForegroundColor Cyan
Write-Host "  Login : admin / admin123" -ForegroundColor Cyan
Write-Host ""
