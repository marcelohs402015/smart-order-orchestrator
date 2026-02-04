# Cursor CLI Setup Guide

This guide helps you set up the Cursor CLI and resolve common dependency issues.

## Installation

Install the Cursor CLI using the official installation command:

### Windows (PowerShell)

```powershell
irm 'https://cursor.com/install?win32=true' | iex
```

### macOS/Linux

```bash
curl -fsSL https://cursor.com/install.sh | sh
```

## Common Issue: Missing Ripgrep Dependency

If you see the following error when running the `agent` command:

```
Could not find ripgrep (rg) binary. Please install ripgrep. Error: rg is not installed
```

The Cursor CLI requires [ripgrep](https://github.com/BurntSushi/ripgrep) (rg) to be installed on your system.

### Quick Fix

We provide installation scripts in this repository:

#### Windows

```powershell
# Run as Administrator
.\scripts\install-ripgrep.ps1
```

Or manually using winget (recommended):

```powershell
winget install BurntSushi.ripgrep.MSVC
```

#### macOS/Linux

```bash
chmod +x scripts/install-ripgrep.sh
./scripts/install-ripgrep.sh
```

### Manual Installation Options

#### Windows

| Method | Command |
|--------|---------|
| **Winget** (recommended) | `winget install BurntSushi.ripgrep.MSVC` |
| **Chocolatey** | `choco install ripgrep` |
| **Scoop** | `scoop install ripgrep` |
| **Manual** | [Download from GitHub Releases](https://github.com/BurntSushi/ripgrep/releases) |

#### macOS

| Method | Command |
|--------|---------|
| **Homebrew** (recommended) | `brew install ripgrep` |
| **MacPorts** | `sudo port install ripgrep` |
| **Cargo** | `cargo install ripgrep` |

#### Linux

| Distribution | Command |
|--------------|---------|
| **Ubuntu/Debian** | `sudo apt install ripgrep` |
| **Fedora** | `sudo dnf install ripgrep` |
| **Arch Linux** | `sudo pacman -S ripgrep` |
| **Alpine** | `sudo apk add ripgrep` |
| **openSUSE** | `sudo zypper install ripgrep` |
| **Void Linux** | `sudo xbps-install -S ripgrep` |
| **Gentoo** | `sudo emerge sys-apps/ripgrep` |

### Verifying Installation

After installation, verify that ripgrep is correctly installed:

```bash
rg --version
```

You should see output similar to:

```
ripgrep 14.1.0
```

### Restart Your Terminal

After installing ripgrep, **restart your terminal** (close and reopen) to ensure the PATH changes take effect.

Then try running the Cursor CLI agent:

```
agent
```

## Troubleshooting

### "rg is not installed" after installation

1. **Restart your terminal** - The PATH may not have been updated in your current session
2. **Check PATH** - Ensure ripgrep's installation directory is in your system PATH
3. **Verify installation** - Run `rg --version` to confirm ripgrep is accessible

### Windows: "Running scripts is disabled"

If you get an execution policy error, run PowerShell as Administrator and execute:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Still Having Issues?

1. Check the [ripgrep installation documentation](https://github.com/BurntSushi/ripgrep#installation)
2. Open an issue in this repository with details about your OS and the error message

## Why is Ripgrep Required?

Ripgrep is an extremely fast search tool written in Rust. The Cursor CLI's `agent` command uses ripgrep for:

- Fast codebase searching
- Pattern matching across files
- Efficient file content analysis

It's a hard dependency because of its superior performance compared to alternatives like `grep` or `find`.

## Additional Resources

- [Cursor Documentation](https://docs.cursor.com/)
- [Ripgrep GitHub Repository](https://github.com/BurntSushi/ripgrep)
- [Ripgrep User Guide](https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md)
