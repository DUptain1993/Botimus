#!/usr/bin/env python3
"""
CROSS-COMPILATION HELPER - Build Windows EXE from Ubuntu
"""
import os
import sys
import subprocess
import platform
import shutil
import tempfile
from pathlib import Path

class CrossBuilder:
    def __init__(self):
        self.os_type = platform.system()
        self.python_version = platform.python_version()
        self.source_file = "botimus.py"
        self.env_file = ".env"
        self.output_dir = "dist/"
    
    def detect_method(self):
        """Detect the best build method for this system."""
        methods = []
        
        # Check for Wine
        if shutil.which('wine'):
            methods.append('wine')
        
        # Check for Docker
        if shutil.which('docker'):
            methods.append('docker')
        
        # Check for GitHub Actions
        methods.append('github')
        
        # Native Windows (if running on Windows)
        if self.os_type == 'Windows':
            methods.insert(0, 'native')
        
        return methods
    
    def build_with_wine(self):
        """Build using Wine."""
        print("[*] Building with Wine...")
        
        # Check if Wine Python is installed
        wine_python = os.path.expanduser("~/.wine/drive_c/Python311/python.exe")
        
        if not os.path.exists(wine_python):
            print("[!] Wine Python not found. Installing...")
            self._install_wine_python()
        
        # Build command
        cmd = [
            'wine', wine_python, '-m', 'PyInstaller',
            '--onefile', '--noconsole',
            '--hidden-import', 'cryptography',
            '--hidden-import', 'requests',
            '--hidden-import', 'win32crypt',
            '--hidden-import', 'wmi',
            '--hidden-import', 'psutil',
            '--add-data', f"{self.env_file};.",
            self.source_file
        ]
        
        subprocess.run(cmd, check=True)
        print("[+] Build complete: dist/botimus.exe")
    
    def _install_wine_python(self):
        """Install Python in Wine."""
        url = "https://www.python.org/ftp/python/3.11.0/python-3.11.0-amd64.exe"
        installer = "python-3.11.0-amd64.exe"
        
        subprocess.run(['wget', '-q', url], check=True)
        subprocess.run(['wine', installer, '/quiet', 'InstallAllUsers=1', 'PrependPath=1'], check=True)
        os.remove(installer)
        
        # Install pip packages
        subprocess.run(['wine', 'pip', 'install', 
                       'cryptography', 'pywin32', 'requests', 
                       'pycryptodome', 'wmi', 'psutil', 'pyinstaller'], check=True)
    
    def build_with_docker(self):
        """Build using Docker."""
        print("[*] Building with Docker...")
        
        # Create Dockerfile
        dockerfile = """
FROM python:3.11-slim

RUN apt-get update && apt-get install -y wine wine32 wine64 wget xvfb
RUN wget -q https://www.python.org/ftp/python/3.11.0/python-3.11.0-amd64.exe
RUN wine python-3.11.0-amd64.exe /quiet InstallAllUsers=1 PrependPath=1
RUN wine pip install cryptography pywin32 requests pycryptodome wmi psutil pyinstaller

WORKDIR /build
ENTRYPOINT ["wine", "C:/Python311/python.exe", "-m", "PyInstaller"]
"""
        
        with open('Dockerfile.build', 'w') as f:
            f.write(dockerfile)
        
        # Build Docker image
        subprocess.run(['docker', 'build', '-f', 'Dockerfile.build', '-t', 'windows-builder', '.'], check=True)
        
        # Build the EXE
        cmd = [
            'docker', 'run', '--rm',
            '-v', f'{os.getcwd()}:/build',
            'windows-builder',
            '--onefile', '--noconsole',
            '--hidden-import', 'cryptography',
            '--hidden-import', 'requests',
            '--hidden-import', 'win32crypt',
            '--hidden-import', 'wmi',
            '--hidden-import', 'psutil',
            '--add-data', f"{self.env_file};.",
            self.source_file
        ]
        
        subprocess.run(cmd, check=True)
        print("[+] Build complete: dist/botimus.exe")
    
    def build_with_github(self):
        """Create GitHub Actions workflow."""
        print("[*] Creating GitHub Actions workflow...")
        
        workflow_dir = Path(".github/workflows")
        workflow_dir.mkdir(parents=True, exist_ok=True)
        
        workflow = """
name: Build Windows EXE

on:
  push:
  workflow_dispatch:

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
        name: botimus-exe
        path: dist/botimus.exe
"""
        
        with open(workflow_dir / 'build.yml', 'w') as f:
            f.write(workflow)
        
        print("[+] GitHub Actions workflow created!")
        print("[+] Push to GitHub and the EXE will be built automatically")
        print("[+] Download the EXE from Actions > Artifacts")
    
    def build_native(self):
        """Native Windows build."""
        print("[*] Building natively on Windows...")
        subprocess.run([
            'pyinstaller', '--onefile', '--noconsole',
            '--hidden-import', 'cryptography',
            '--hidden-import', 'requests',
            '--hidden-import', 'win32crypt',
            '--hidden-import', 'wmi',
            '--hidden-import', 'psutil',
            '--add-data', f"{self.env_file};.",
            self.source_file
        ], check=True)
        print("[+] Build complete: dist/botimus.exe")
    
    def run(self):
        """Run the build process."""
        print("=" * 60)
        print("🔨 CROSS-COMPILATION HELPER")
        print(f"OS: {self.os_type}")
        print(f"Python: {self.python_version}")
        print("=" * 60)
        
        methods = self.detect_method()
        print(f"Available methods: {', '.join(methods)}")
        print()
        
        if self.os_type == 'Windows':
            print("[*] Running on Windows - using native build")
            self.build_native()
            return
        
        # On Linux, offer choices
        print("Select build method:")
        for i, method in enumerate(methods):
            print(f"  {i+1}) {method}")
        
        choice = input(f"Choose [1-{len(methods)}]: ")
        try:
            idx = int(choice) - 1
            method = methods[idx]
        except:
            print("[!] Invalid choice, using first available")
            method = methods[0]
        
        if method == 'wine':
            self.build_with_wine()
        elif method == 'docker':
            self.build_with_docker()
        elif method == 'github':
            self.build_with_github()
        elif method == 'native':
            self.build_native()
        else:
            print(f"[!] Unknown method: {method}")

if __name__ == "__main__":
    builder = CrossBuilder()
    builder.run()
