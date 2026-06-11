@echo off
title EVMS - Enterprise Visitor Management System
cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
    echo Creation de l'environnement Python...
    python -m venv .venv
    .venv\Scripts\python.exe -m pip install -r requirements.txt -q
)

if not exist "db.sqlite3" (
    echo Initialisation de la base de donnees...
    .venv\Scripts\python.exe manage.py migrate --noinput
    .venv\Scripts\python.exe manage.py seed_data
    .venv\Scripts\python.exe manage.py collectstatic --noinput
)

echo.
echo =============================================
echo   EVMS demarre sur http://127.0.0.1:8000
echo   Login : admin / admin123
echo =============================================
echo.

.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
pause
