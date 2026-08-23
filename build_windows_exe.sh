#!/bin/bash
# ============================================================
# BUILD WINDOWS EXE ON UBUNTU - Cross-Compilation Guide
# ============================================================
#
# This script builds a Windows executable from Python source
# on Ubuntu using PyInstaller with Wine or cross-compilation.
#
# ============================================================

set -e

echo "🔨 BUILDING WINDOWS EXECUTABLE ON UBUNTU"
echo "=========================================="
echo ""

# ------------------------------------------------------------------
# METHOD 1: Using PyInstaller with Wine (Recommended)
# ------------------------------------------------------------------
build_with_wine() {
    echo "[*] Method 1: PyInstaller with Wine"
    
    # Install Wine if not present
    if ! command -v wine &> /dev/null; then
        echo "[*] Installing Wine..."
        sudo dpkg --add-architecture i386
        sudo apt-get update
        sudo apt-get install -y wine wine32 wine64
    fi
    
    # Install Python for Windows via Wine
    echo "[*] Installing Python for Windows..."
    if [ ! -f "/home/$USER/.wine/drive_c/Python311/python.exe" ]; then
        wget -q https://www.python.org/ftp/python/3.11.0/python-3.11.0-amd64.exe
        wine python-3.11.0-amd64.exe /quiet InstallAllUsers=1 PrependPath=1
        rm python-3.11.0-amd64.exe
    fi
    
    # Install dependencies in Wine
    echo "[*] Installing Python dependencies in Wine..."
    wine pip install cryptography pywin32 requests pycryptodome wmi psutil pyinstaller
    
    # Build the EXE
    echo "[*] Building EXE with PyInstaller..."
    wine pyinstaller --onefile --noconsole \
        --hidden-import "cryptography" \
        --hidden-import "requests" \
        --hidden-import "win32crypt" \
        --hidden-import "wmi" \
        --hidden-import "psutil" \
        --add-data ".env:." \
        botimus.py
    
    echo "[+] EXE built: dist/botimus.exe"
}

# ------------------------------------------------------------------
# METHOD 2: Using PyInstaller with Python for Windows (via Wine)
# ------------------------------------------------------------------
build_with_wine_python() {
    echo "[*] Method 2: PyInstaller via Wine Python"
    
    # Use the Wine Python we just installed
    wine "C:/Python311/python.exe" -m PyInstaller --onefile --noconsole \
        --hidden-import "cryptography" \
        --hidden-import "requests" \
        --hidden-import "win32crypt" \
        --hidden-import "wmi" \
        --hidden-import "psutil" \
        --add-data ".env;." \
        botimus.py
    
    echo "[+] EXE built: dist/botimus.exe"
}

# ------------------------------------------------------------------
# METHOD 3: Using PyInstaller with PE Utilities
# ------------------------------------------------------------------
build_with_pe_utils() {
    echo "[*] Method 3: PyInstaller with PE Utilities"
    
    # Install PE utilities
    sudo apt-get install -y binutils-mingw-w64 mingw-w64
    
    # Install Python dependencies (native)
    pip install pyinstaller cryptography requests pycryptodome psutil
    
    # Build with PyInstaller
    pyinstaller --onefile --noconsole \
        --hidden-import "cryptography" \
        --hidden-import "requests" \
        --hidden-import "win32crypt" \
        --hidden-import "wmi" \
        --hidden-import "psutil" \
        --add-data ".env:." \
        botimus.py
    
    echo "[+] EXE built: dist/botimus.exe"
}

# ------------------------------------------------------------------
# METHOD 4: Using Docker (Most Reliable)
# ------------------------------------------------------------------
build_with_docker() {
    echo "[*] Method 4: Docker Windows Build"
    
    # Create Dockerfile
    cat > Dockerfile.build << 'EOF'
FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    wine wine32 wine64 \
    wget \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

RUN wget -q https://www.python.org/ftp/python/3.11.0/python-3.11.0-amd64.exe
RUN wine python-3.11.0-amd64.exe /quiet InstallAllUsers=1 PrependPath=1
RUN wine pip install cryptography pywin32 requests pycryptodome wmi psutil pyinstaller

WORKDIR /build
ENTRYPOINT ["wine", "pyinstaller"]
EOF

    # Build Docker image
    docker build -f Dockerfile.build -t windows-builder .
    
    # Build the EXE
    docker run --rm -v $(pwd):/build windows-builder \
        --onefile --noconsole \
        --hidden-import "cryptography" \
        --hidden-import "requests" \
        --hidden-import "win32crypt" \
        --hidden-import "wmi" \
        --hidden-import "psutil" \
        --add-data ".env;." \
        botimus.py
    
    echo "[+] EXE built: dist/botimus.exe"
}

# ------------------------------------------------------------------
# METHOD 5: Using GitHub Actions (Free Windows Build)
# ------------------------------------------------------------------
build_with_github_actions() {
    echo "[*] Method 5: GitHub Actions Build"
    
    # Create GitHub Actions workflow
    mkdir -p .github/workflows
    cat > .github/workflows/build.yml << 'EOF'
name: Build Windows EXE

on: [push, workflow_dispatch]

jobs:
  build:
    runs-on: windows-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.11'
    
    - name: Install dependencies
      run: |
        pip install cryptography pywin32 requests pycryptodome wmi psutil pyinstaller
    
    - name: Build EXE
      run: |
        pyinstaller --onefile --noconsole `
          --hidden-import cryptography `
          --hidden-import requests `
          --hidden-import win32crypt `
          --hidden-import wmi `
          --hidden-import psutil `
          --add-data ".env;." `
          botimus.py
    
    - name: Upload artifact
      uses: actions/upload-artifact@v3
      with:
        name: windows-exe
        path: dist/botimus.exe
EOF

    echo "[+] GitHub Actions workflow created at .github/workflows/build.yml"
    echo "[+] Push to GitHub and the EXE will be built automatically"
}

# ------------------------------------------------------------------
# Quick Build Script (Recommended for Ubuntu)
# ------------------------------------------------------------------
quick_build() {
    echo "[*] Quick Build - Using PyInstaller with Python for Windows"
    
    # Install dependencies
    pip3 install pyinstaller cryptography pywin32 requests pycryptodome wmi psutil
    
    # Configure PyInstaller for cross-compilation
    cat > botimus.spec << 'EOF'
# -*- mode: python ; coding: utf-8 -*-

block_cipher = None

a = Analysis(
    ['botimus.py'],
    pathex=[],
    binaries=[],
    datas=[('.env', '.')],
    hiddenimports=['cryptography', 'requests', 'win32crypt', 'wmi', 'psutil'],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

pyd = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

exe = EXE(
    pyd,
    a.scripts,
    a.binaries,
    a.zipfiles,
    a.datas,
    [],
    name='botimus',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon=None,
)
EOF

    # Build using the spec file
    pyinstaller botimus.spec
    
    echo "[+] EXE built: dist/botimus.exe"
}

# ------------------------------------------------------------------
# MAIN
# ------------------------------------------------------------------
echo "Select build method:"
echo "1) Wine + PyInstaller (Recommended)"
echo "2) Wine Python + PyInstaller"
echo "3) PE Utilities + PyInstaller"
echo "4) Docker Windows Build"
echo "5) GitHub Actions (Free)"
echo "6) Quick Build"
echo ""
read -p "Choose [1-6]: " choice

case $choice in
    1) build_with_wine ;;
    2) build_with_wine_python ;;
    3) build_with_pe_utils ;;
    4) build_with_docker ;;
    5) build_with_github_actions ;;
    6) quick_build ;;
    *) echo "Invalid choice"; exit 1 ;;
esac

echo ""
echo "=========================================="
echo "✅ BUILD COMPLETE!"
echo "📁 EXE: dist/botimus.exe"
echo "=========================================="
echo ""
echo "🔧 To test the EXE on Ubuntu (with Wine):"
echo "   wine dist/botimus.exe"
echo ""
echo "🚀 To transfer to Windows:"
echo "   scp dist/botimus.exe user@windows:/path/"
echo "   Or upload to file host for distribution"
echo "=========================================="
