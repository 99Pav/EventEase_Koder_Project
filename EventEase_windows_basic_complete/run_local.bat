@echo off
REM EventEase - FINAL RUNNER (Robust Auto Installer)
cd /d "%~dp0"

echo ------------------------------------------------------
echo [1/5] Checking Python installation...
echo ------------------------------------------------------
python --version >nul 2>&1
if errorlevel 1 (
  echo Python not found. Please install Python 3.10+ and add it to PATH.
  pause
  exit /b 1
)

echo ------------------------------------------------------
echo [2/5] Ensuring pip is available and up to date...
echo ------------------------------------------------------
python -m ensurepip --upgrade
python -m pip install --upgrade pip setuptools wheel

echo ------------------------------------------------------
echo [3/5] Installing dependencies one by one (may show warnings)...
echo ------------------------------------------------------
for %%P in (fastapi uvicorn SQLAlchemy "pydantic[email]" passlib python-jose loguru python-multipart email-validator) do (
  echo Installing %%P ...
  python -m pip install %%P --quiet || echo [Warning] %%P may have failed to install.
)

echo ------------------------------------------------------
echo [4/5] Initializing database, admin user, and sample events...
echo ------------------------------------------------------
if exist backend\\app\\init_db.py (
  python -m backend.app.init_db
) else (
  echo init_db.py not found - skipping DB init.
)

echo ------------------------------------------------------
echo [5/5] Starting FastAPI server at http://127.0.0.1:8000
echo ------------------------------------------------------
python -m uvicorn backend.app.main:app --host 127.0.0.1 --port 8000 --reload
pause
