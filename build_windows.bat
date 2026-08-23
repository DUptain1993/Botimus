@echo off
REM ============================================================
REM BUILD WINDOWS EXE - Native Windows Build
REM ============================================================
REM Run this on Windows to build the EXE natively
REM ============================================================

echo ==========================================
echo BUILDING WINDOWS EXE
echo ==========================================

REM Install dependencies
echo Installing Python dependencies...
pip install cryptography pywin32 requests pycryptodome wmi psutil pyinstaller

REM Build the EXE
echo Building EXE...
pyinstaller --onefile --noconsole ^
    --hidden-import cryptography ^
    --hidden-import requests ^
    --hidden-import win32crypt ^
    --hidden-import wmi ^
    --hidden-import psutil ^
    --add-data ".env;." ^
    botimus.py

echo ==========================================
echo ✅ BUILD COMPLETE!
echo 📁 EXE: dist/botimus.exe
echo ==========================================
pause
