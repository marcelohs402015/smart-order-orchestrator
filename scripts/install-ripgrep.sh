#!/bin/bash
#
# Ripgrep Installer for Cursor CLI Agent
# 
# This script installs ripgrep (rg), a fast search tool required by the
# Cursor CLI agent command.
#
# Usage: ./install-ripgrep.sh [method]
#   method: auto (default), brew, apt, dnf, pacman, cargo, manual
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_step() {
    echo -e "\n${CYAN}[*] $1${NC}"
}

print_success() {
    echo -e "${GREEN}[✓] $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}[!] $1${NC}"
}

print_error() {
    echo -e "${RED}[✗] $1${NC}"
}

# Check if ripgrep is already installed
check_ripgrep() {
    if command -v rg &> /dev/null; then
        return 0
    fi
    return 1
}

# Check if a command exists
command_exists() {
    command -v "$1" &> /dev/null
}

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ -f /etc/debian_version ]]; then
        echo "debian"
    elif [[ -f /etc/fedora-release ]]; then
        echo "fedora"
    elif [[ -f /etc/arch-release ]]; then
        echo "arch"
    elif [[ -f /etc/alpine-release ]]; then
        echo "alpine"
    else
        echo "unknown"
    fi
}

# Install via Homebrew (macOS/Linux)
install_brew() {
    print_step "Installing ripgrep via Homebrew..."
    
    if ! command_exists brew; then
        print_warning "Homebrew is not installed."
        return 1
    fi
    
    if brew install ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via Homebrew!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via Homebrew."
    return 1
}

# Install via APT (Debian/Ubuntu)
install_apt() {
    print_step "Installing ripgrep via APT..."
    
    if ! command_exists apt-get; then
        print_warning "APT is not available on this system."
        return 1
    fi
    
    if sudo apt-get update && sudo apt-get install -y ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via APT!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via APT."
    return 1
}

# Install via DNF (Fedora/RHEL)
install_dnf() {
    print_step "Installing ripgrep via DNF..."
    
    if ! command_exists dnf; then
        print_warning "DNF is not available on this system."
        return 1
    fi
    
    if sudo dnf install -y ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via DNF!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via DNF."
    return 1
}

# Install via Pacman (Arch Linux)
install_pacman() {
    print_step "Installing ripgrep via Pacman..."
    
    if ! command_exists pacman; then
        print_warning "Pacman is not available on this system."
        return 1
    fi
    
    if sudo pacman -S --noconfirm ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via Pacman!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via Pacman."
    return 1
}

# Install via APK (Alpine Linux)
install_apk() {
    print_step "Installing ripgrep via APK..."
    
    if ! command_exists apk; then
        print_warning "APK is not available on this system."
        return 1
    fi
    
    if sudo apk add ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via APK!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via APK."
    return 1
}

# Install via Cargo (Rust)
install_cargo() {
    print_step "Installing ripgrep via Cargo (Rust)..."
    
    if ! command_exists cargo; then
        print_warning "Cargo is not installed. Install Rust first: https://rustup.rs/"
        return 1
    fi
    
    if cargo install ripgrep; then
        if check_ripgrep; then
            print_success "Ripgrep installed successfully via Cargo!"
            return 0
        fi
    fi
    
    print_warning "Failed to install via Cargo."
    return 1
}

# Install via manual download
install_manual() {
    print_step "Installing ripgrep via manual download..."
    
    local VERSION="14.1.0"
    local OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    local ARCH=$(uname -m)
    
    # Determine download URL based on OS and architecture
    local DOWNLOAD_URL=""
    
    if [[ "$OS" == "darwin" ]]; then
        if [[ "$ARCH" == "arm64" ]]; then
            DOWNLOAD_URL="https://github.com/BurntSushi/ripgrep/releases/download/${VERSION}/ripgrep-${VERSION}-aarch64-apple-darwin.tar.gz"
        else
            DOWNLOAD_URL="https://github.com/BurntSushi/ripgrep/releases/download/${VERSION}/ripgrep-${VERSION}-x86_64-apple-darwin.tar.gz"
        fi
    elif [[ "$OS" == "linux" ]]; then
        if [[ "$ARCH" == "x86_64" ]]; then
            DOWNLOAD_URL="https://github.com/BurntSushi/ripgrep/releases/download/${VERSION}/ripgrep-${VERSION}-x86_64-unknown-linux-musl.tar.gz"
        elif [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
            DOWNLOAD_URL="https://github.com/BurntSushi/ripgrep/releases/download/${VERSION}/ripgrep-${VERSION}-aarch64-unknown-linux-gnu.tar.gz"
        fi
    fi
    
    if [[ -z "$DOWNLOAD_URL" ]]; then
        print_error "Unsupported OS/Architecture: $OS/$ARCH"
        return 1
    fi
    
    local INSTALL_DIR="$HOME/.local/bin"
    local TEMP_DIR=$(mktemp -d)
    
    echo "Downloading ripgrep v${VERSION}..."
    
    if curl -sL "$DOWNLOAD_URL" | tar xz -C "$TEMP_DIR"; then
        mkdir -p "$INSTALL_DIR"
        
        # Find and copy the binary
        local RG_BIN=$(find "$TEMP_DIR" -name "rg" -type f | head -1)
        if [[ -n "$RG_BIN" ]]; then
            cp "$RG_BIN" "$INSTALL_DIR/rg"
            chmod +x "$INSTALL_DIR/rg"
            
            # Add to PATH if not already there
            if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
                echo ""
                echo "Adding $INSTALL_DIR to PATH..."
                
                # Detect shell and update appropriate config
                local SHELL_RC=""
                if [[ -n "$ZSH_VERSION" ]] || [[ "$SHELL" == *"zsh"* ]]; then
                    SHELL_RC="$HOME/.zshrc"
                elif [[ -n "$BASH_VERSION" ]] || [[ "$SHELL" == *"bash"* ]]; then
                    SHELL_RC="$HOME/.bashrc"
                fi
                
                if [[ -n "$SHELL_RC" ]]; then
                    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
                    echo "Added PATH to $SHELL_RC"
                fi
                
                export PATH="$INSTALL_DIR:$PATH"
            fi
            
            rm -rf "$TEMP_DIR"
            
            if check_ripgrep; then
                print_success "Ripgrep installed successfully to $INSTALL_DIR/rg"
                return 0
            fi
        fi
    fi
    
    rm -rf "$TEMP_DIR"
    print_warning "Failed to install manually."
    return 1
}

# Auto-detect and install
install_auto() {
    local OS=$(detect_os)
    
    case "$OS" in
        macos)
            install_brew && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
        debian)
            install_apt && return 0
            install_brew && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
        fedora)
            install_dnf && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
        arch)
            install_pacman && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
        alpine)
            install_apk && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
        *)
            # Try common methods
            install_brew && return 0
            install_cargo && return 0
            install_manual && return 0
            ;;
    esac
    
    return 1
}

# Main
main() {
    local METHOD="${1:-auto}"
    
    echo ""
    echo -e "${CYAN}============================================${NC}"
    echo -e "${CYAN}  Ripgrep Installer for Cursor CLI Agent   ${NC}"
    echo -e "${CYAN}============================================${NC}"
    
    # Check if already installed
    if check_ripgrep; then
        local RG_VERSION=$(rg --version | head -1)
        print_success "Ripgrep is already installed: $RG_VERSION"
        echo ""
        echo -e "${GREEN}You can now use the Cursor CLI agent command!${NC}"
        exit 0
    fi
    
    echo ""
    echo "Ripgrep (rg) is required by Cursor CLI's agent command."
    echo "This script will install it for you."
    echo ""
    
    local INSTALLED=false
    
    case "$METHOD" in
        auto)   install_auto && INSTALLED=true ;;
        brew)   install_brew && INSTALLED=true ;;
        apt)    install_apt && INSTALLED=true ;;
        dnf)    install_dnf && INSTALLED=true ;;
        pacman) install_pacman && INSTALLED=true ;;
        cargo)  install_cargo && INSTALLED=true ;;
        manual) install_manual && INSTALLED=true ;;
        *)
            print_error "Unknown method: $METHOD"
            echo "Usage: $0 [auto|brew|apt|dnf|pacman|cargo|manual]"
            exit 1
            ;;
    esac
    
    echo ""
    
    if $INSTALLED; then
        echo -e "${GREEN}============================================${NC}"
        echo -e "${GREEN}  Installation Complete!                   ${NC}"
        echo -e "${GREEN}============================================${NC}"
        echo ""
        echo "You may need to restart your terminal for changes to take effect."
        echo ""
        echo -e "${CYAN}Then you can run:${NC}"
        echo -e "${YELLOW}  agent${NC}"
        echo ""
    else
        echo -e "${RED}============================================${NC}"
        echo -e "${RED}  Installation Failed                      ${NC}"
        echo -e "${RED}============================================${NC}"
        echo ""
        echo "Please try installing ripgrep manually:"
        echo ""
        echo -e "${CYAN}macOS (Homebrew):${NC}"
        echo "  brew install ripgrep"
        echo ""
        echo -e "${CYAN}Ubuntu/Debian:${NC}"
        echo "  sudo apt install ripgrep"
        echo ""
        echo -e "${CYAN}Fedora:${NC}"
        echo "  sudo dnf install ripgrep"
        echo ""
        echo -e "${CYAN}Arch Linux:${NC}"
        echo "  sudo pacman -S ripgrep"
        echo ""
        echo -e "${CYAN}Via Cargo (Rust):${NC}"
        echo "  cargo install ripgrep"
        echo ""
        echo -e "${CYAN}Manual download:${NC}"
        echo "  https://github.com/BurntSushi/ripgrep/releases"
        echo ""
        exit 1
    fi
}

main "$@"
