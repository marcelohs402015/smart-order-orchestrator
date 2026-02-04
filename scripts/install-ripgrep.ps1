#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Installs ripgrep (rg) on Windows for use with Cursor CLI Agent.

.DESCRIPTION
    This script installs ripgrep, a fast search tool required by the Cursor CLI
    agent command. It supports multiple installation methods:
    - Winget (Windows Package Manager)
    - Chocolatey
    - Scoop
    - Manual download from GitHub

.NOTES
    Author: Smart Order Orchestrator Team
    Version: 1.0.0
    Requires: PowerShell 5.1 or later
#>

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet("auto", "winget", "choco", "scoop", "manual")]
    [string]$Method = "auto"
)

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host "`n[*] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[✓] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[!] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[✗] $Message" -ForegroundColor Red
}

function Test-RipgrepInstalled {
    try {
        $null = Get-Command rg -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Test-CommandExists {
    param([string]$Command)
    try {
        $null = Get-Command $Command -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}

function Install-ViaWinget {
    Write-Step "Installing ripgrep via Winget..."
    
    if (-not (Test-CommandExists "winget")) {
        Write-Warning "Winget is not available on this system."
        return $false
    }
    
    try {
        winget install BurntSushi.ripgrep.MSVC --accept-package-agreements --accept-source-agreements
        
        # Refresh PATH
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        if (Test-RipgrepInstalled) {
            Write-Success "Ripgrep installed successfully via Winget!"
            return $true
        }
    }
    catch {
        Write-Warning "Failed to install via Winget: $_"
    }
    
    return $false
}

function Install-ViaChocolatey {
    Write-Step "Installing ripgrep via Chocolatey..."
    
    if (-not (Test-CommandExists "choco")) {
        Write-Warning "Chocolatey is not installed on this system."
        return $false
    }
    
    try {
        choco install ripgrep -y
        
        # Refresh PATH
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
        
        if (Test-RipgrepInstalled) {
            Write-Success "Ripgrep installed successfully via Chocolatey!"
            return $true
        }
    }
    catch {
        Write-Warning "Failed to install via Chocolatey: $_"
    }
    
    return $false
}

function Install-ViaScoop {
    Write-Step "Installing ripgrep via Scoop..."
    
    if (-not (Test-CommandExists "scoop")) {
        Write-Warning "Scoop is not installed on this system."
        return $false
    }
    
    try {
        scoop install ripgrep
        
        if (Test-RipgrepInstalled) {
            Write-Success "Ripgrep installed successfully via Scoop!"
            return $true
        }
    }
    catch {
        Write-Warning "Failed to install via Scoop: $_"
    }
    
    return $false
}

function Install-ManualDownload {
    Write-Step "Installing ripgrep via manual download from GitHub..."
    
    $ripgrepVersion = "14.1.0"
    $architecture = if ([Environment]::Is64BitOperatingSystem) { "x86_64" } else { "i686" }
    $downloadUrl = "https://github.com/BurntSushi/ripgrep/releases/download/$ripgrepVersion/ripgrep-$ripgrepVersion-$architecture-pc-windows-msvc.zip"
    $installDir = "$env:LOCALAPPDATA\ripgrep"
    $zipPath = "$env:TEMP\ripgrep.zip"
    
    try {
        Write-Host "Downloading ripgrep v$ripgrepVersion..."
        
        # Download the ZIP file
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing
        
        # Create installation directory
        if (Test-Path $installDir) {
            Remove-Item -Path $installDir -Recurse -Force
        }
        New-Item -ItemType Directory -Path $installDir -Force | Out-Null
        
        # Extract ZIP
        Write-Host "Extracting to $installDir..."
        Expand-Archive -Path $zipPath -DestinationPath $installDir -Force
        
        # Move contents from nested folder to install dir
        $extractedFolder = Get-ChildItem -Path $installDir -Directory | Select-Object -First 1
        if ($extractedFolder) {
            Get-ChildItem -Path $extractedFolder.FullName | Move-Item -Destination $installDir -Force
            Remove-Item -Path $extractedFolder.FullName -Force
        }
        
        # Add to PATH if not already there
        $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($userPath -notlike "*$installDir*") {
            Write-Host "Adding ripgrep to user PATH..."
            [Environment]::SetEnvironmentVariable("Path", "$userPath;$installDir", "User")
            $env:Path = "$env:Path;$installDir"
        }
        
        # Cleanup
        Remove-Item -Path $zipPath -Force -ErrorAction SilentlyContinue
        
        if (Test-RipgrepInstalled) {
            Write-Success "Ripgrep installed successfully via manual download!"
            Write-Host "  Location: $installDir\rg.exe"
            return $true
        }
    }
    catch {
        Write-Warning "Failed to install manually: $_"
    }
    
    return $false
}

# Main execution
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Ripgrep Installer for Cursor CLI Agent  " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Check if already installed
if (Test-RipgrepInstalled) {
    $rgVersion = (rg --version | Select-Object -First 1)
    Write-Success "Ripgrep is already installed: $rgVersion"
    Write-Host ""
    Write-Host "You can now use the Cursor CLI agent command!" -ForegroundColor Green
    exit 0
}

Write-Host ""
Write-Host "Ripgrep (rg) is required by Cursor CLI's agent command."
Write-Host "This script will install it for you."
Write-Host ""

$installed = $false

switch ($Method) {
    "auto" {
        # Try each method in order of preference
        $installed = Install-ViaWinget
        if (-not $installed) { $installed = Install-ViaChocolatey }
        if (-not $installed) { $installed = Install-ViaScoop }
        if (-not $installed) { $installed = Install-ManualDownload }
    }
    "winget" { $installed = Install-ViaWinget }
    "choco" { $installed = Install-ViaChocolatey }
    "scoop" { $installed = Install-ViaScoop }
    "manual" { $installed = Install-ManualDownload }
}

Write-Host ""

if ($installed) {
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "  Installation Complete!                   " -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "You may need to restart your terminal for changes to take effect."
    Write-Host ""
    Write-Host "Then you can run:" -ForegroundColor Cyan
    Write-Host "  agent" -ForegroundColor Yellow
    Write-Host ""
}
else {
    Write-Host "============================================" -ForegroundColor Red
    Write-Host "  Installation Failed                      " -ForegroundColor Red
    Write-Host "============================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please try installing ripgrep manually:"
    Write-Host ""
    Write-Host "Option 1 - Using Winget (recommended):" -ForegroundColor Cyan
    Write-Host "  winget install BurntSushi.ripgrep.MSVC"
    Write-Host ""
    Write-Host "Option 2 - Using Chocolatey:" -ForegroundColor Cyan
    Write-Host "  choco install ripgrep"
    Write-Host ""
    Write-Host "Option 3 - Using Scoop:" -ForegroundColor Cyan
    Write-Host "  scoop install ripgrep"
    Write-Host ""
    Write-Host "Option 4 - Manual download:" -ForegroundColor Cyan
    Write-Host "  https://github.com/BurntSushi/ripgrep/releases"
    Write-Host ""
    exit 1
}
