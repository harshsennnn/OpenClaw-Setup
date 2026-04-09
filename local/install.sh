#!/bin/bash
# OpenClaw Bare-Metal Installer
# Interactive setup for multiple Linux distributions
set -e

echo "=========================================="
echo "    OpenClaw Bare-Metal Installation"
echo "=========================================="

# ─── Detect if running as root ────────────────────────────────────────────────
if [ "$EUID" -eq 0 ]; then
    SUDO=""
else
    SUDO="sudo"
fi

# ─── OS selection ─────────────────────────────────────────────────────────────
echo "Select your operating system to proceed:"

options=(
    "Ubuntu / Debian"
    "Arch Linux"
    "Fedora"
    "CentOS / RHEL"
    "Exit"
)

select opt in "${options[@]}"
do
    case $opt in
        "Ubuntu / Debian")
            echo "--> Preparing installation for Ubuntu/Debian..."
            $SUDO apt update && $SUDO apt upgrade -y
            $SUDO apt install -y curl git build-essential
            # Node.js 22 LTS via NodeSource (meets openclaw's 22.14+ requirement)
            curl -fsSL https://deb.nodesource.com/setup_22.x | $SUDO -E bash -
            $SUDO apt install -y nodejs
            break
            ;;
        "Arch Linux")
            echo "--> Preparing installation for Arch Linux..."
            $SUDO pacman -Syu --needed base-devel curl git nodejs npm
            break
            ;;
        "Fedora")
            echo "--> Preparing installation for Fedora..."
            $SUDO dnf update -y
            $SUDO dnf groupinstall -y "Development Tools"
            $SUDO dnf install -y curl git nodejs
            break
            ;;
        "CentOS / RHEL")
            echo "--> Preparing installation for RHEL-based system..."
            $SUDO dnf update -y
            $SUDO dnf install -y curl git gcc-c++ make
            curl -fsSL https://rpm.nodesource.com/setup_22.x | $SUDO bash -
            $SUDO dnf install -y nodejs
            break
            ;;
        "Exit")
            echo "Installation cancelled."
            exit 0
            ;;
        *)
            echo "Invalid option. Please choose 1-5."
            ;;
    esac
done

# ─── Verify Node ──────────────────────────────────────────────────────────────
echo "------------------------------------------"
echo "🔍 Verifying environment..."
node -v
npm -v

# ─── PATH fix: ensure global npm bin is reachable ─────────────────────────────
NPM_BIN="$(npm prefix -g)/bin"
if [[ ":$PATH:" != *":$NPM_BIN:"* ]]; then
    echo "⚠️  Adding npm global bin to PATH for this session..."
    export PATH="$NPM_BIN:$PATH"

    # Persist to shell rc file
    SHELL_RC=""
    if [ -f "$HOME/.zshrc" ]; then
        SHELL_RC="$HOME/.zshrc"
    elif [ -f "$HOME/.bashrc" ]; then
        SHELL_RC="$HOME/.bashrc"
    fi

    if [ -n "$SHELL_RC" ]; then
        echo "" >> "$SHELL_RC"
        echo "# Added by openclaw installer" >> "$SHELL_RC"
        echo 'export PATH="$(npm prefix -g)/bin:$PATH"' >> "$SHELL_RC"
        echo "✅ PATH updated in $SHELL_RC — open a new terminal after install."
    fi
fi

# ─── Install OpenClaw ─────────────────────────────────────────────────────────
echo "------------------------------------------"
echo "🛠️  Installing OpenClaw CLI..."

# Use official package name from npm registry
npm install -g openclaw@latest

# ─── Verify CLI is accessible ─────────────────────────────────────────────────
if ! command -v openclaw &> /dev/null; then
    echo ""
    echo "❌ 'openclaw' command not found after install."
    echo "   Try opening a new terminal, or run:"
    echo "   export PATH=\"\$(npm prefix -g)/bin:\$PATH\""
    exit 1
fi

openclaw --version

# ─── Onboarding ───────────────────────────────────────────────────────────────
echo "------------------------------------------"
echo "⚙️  Starting OpenClaw onboarding..."
echo "   (installs daemon + runs guided setup)"
echo ""
openclaw onboard --install-daemon

# ─── Done ─────────────────────────────────────────────────────────────────────
echo "=========================================="
echo "✅ SUCCESS: OpenClaw is now installed!"
echo ""
echo "Next steps:"
echo "  openclaw gateway status   → check the gateway is running"
echo "  openclaw doctor           → verify configuration health"
echo "  openclaw gateway start    → start the gateway if not running"
echo "=========================================="
