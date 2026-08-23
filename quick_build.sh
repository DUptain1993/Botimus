#!/bin/bash
# ============================================================
# QUICK BUILD - One Command Windows EXE Build on Ubuntu
# ============================================================

echo "🔨 BUILDING WINDOWS EXE ON UBUNTU"
echo "=================================="

# Step 1: Install dependencies
echo "[1/4] Installing dependencies..."
pip3 install --user pyinstaller cryptography requests pycryptodome psutil

# Step 2: Install Wine and Python for Windows
echo "[2/4] Setting up Wine..."
if ! command -v wine &> /dev/null; then
    sudo apt-get update
    sudo apt-get install -y wine wine32 wine64
fi

# Step 3: Install Python for Windows
echo "[3/4] Installing Python for Windows..."
if [ ! -f "$HOME/.wine/drive_c/Python311/python.exe" ]; then
    wget -q https://www.python.org/ftp/python/3.11.0/python-3.11.0-amd64.exe
    wine python-3.11.0-amd64.exe /quiet InstallAllUsers=1 PrependPath=1
    rm python-3.11.0-amd64.exe
fi

# Step 4: Install Python packages in Wine
echo "[4/4] Installing Python packages..."
wine pip install --quiet cryptography pywin32 requests pycryptodome wmi psutil pyinstaller

# Step 5: Build the EXE
echo "[*] Building EXE..."
wine pyinstaller --onefile --noconsole \
    --hidden-import cryptography \
    --hidden-import requests \
    --hidden-import win32crypt \
    --hidden-import wmi \
    --hidden-import psutil \
    --add-data ".env;." \
    botimus.py

echo ""
echo "=================================="
echo "✅ BUILD COMPLETE!"
echo "📁 EXE: dist/botimus.exe"
echo "=================================="
echo ""
echo "🔧 Test with: wine dist/botimus.exe"
echo "📤 Transfer: scp dist/botimus.exe user@windows:/path/"
echo "=================================="
