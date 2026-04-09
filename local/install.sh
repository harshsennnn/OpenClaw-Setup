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

# ─── OS selection: install system deps only (curl, git, build tools) ──────────
# Node.js is NOT installed system-wide here — the OpenClaw local prefix
# installer (install-cli.sh) handles Node under ~/.openclaw, which avoids
# EACCES permission errors from writing to /usr/lib/node_modules.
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
            echo "--> Installing system dependencies for Ubuntu/Debian..."
            $SUDO apt update && $SUDO apt upgrade -y
            $SUDO apt install -y curl git build-essential
            break
            ;;
        "Arch Linux")
            echo "--> Installing system dependencies for Arch Linux..."
            $SUDO pacman -Syu --needed base-devel curl git
            break
            ;;
        "Fedora")
            echo "--> Installing system dependencies for Fedora..."
            $SUDO dnf update -y
            $SUDO dnf groupinstall -y "Development Tools"
            $SUDO dnf install -y curl git
            break
            ;;
        "CentOS / RHEL")
            echo "--> Installing system dependencies for CentOS/RHEL..."
            $SUDO dnf update -y
            $SUDO dnf install -y curl git gcc-c++ make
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

# ─── Install OpenClaw via official local prefix installer ─────────────────────
# install-cli.sh installs both Node and OpenClaw under ~/.openclaw
# — no sudo required, no writes to /usr/lib/node_modules.
# Source: https://openclaw.ai/install-cli.sh (official docs)
echo "------------------------------------------"
echo "🛠️  Installing OpenClaw CLI..."
echo "   (Node + OpenClaw will be installed under ~/.openclaw)"
echo ""
curl -fsSL https://openclaw.ai/install-cli.sh | bash

# ─── Reload PATH so openclaw is usable in this session ────────────────────────
# install-cli.sh writes to ~/.bashrc or ~/.zshrc, but those only apply to
# new shells. We export the bin path directly so the rest of this script
# can call openclaw without needing to open a new terminal.
export PATH="$HOME/.openclaw/bin:$PATH"

if [ -f "$HOME/.zshrc" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.zshrc" 2>/dev/null || true
elif [ -f "$HOME/.bashrc" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.bashrc" 2>/dev/null || true
fi

# ─── Verify CLI is accessible ─────────────────────────────────────────────────
echo "------------------------------------------"
echo "🔍 Verifying installation..."

if ! command -v openclaw &> /dev/null; then
    echo ""
    echo "❌ 'openclaw' command not found after install."
    echo ""
    echo "   This usually means ~/.openclaw/bin is not in your PATH yet."
    echo "   Fix it by running:"
    echo ""
    echo "       export PATH=\"\$HOME/.openclaw/bin:\$PATH\""
    echo ""
    echo "   To make it permanent, add the above line to ~/.bashrc or ~/.zshrc"
    echo "   then open a new terminal and re-run this script."
    exit 1
fi

openclaw --version

# ─── Onboarding + daemon install ──────────────────────────────────────────────
# --install-daemon sets up a systemd user service on Linux/WSL2 so the
# gateway starts automatically on login (from official docs).
echo "------------------------------------------"
echo "⚙️  Starting OpenClaw onboarding..."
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
