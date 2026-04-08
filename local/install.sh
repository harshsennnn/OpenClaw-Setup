#!/bin/bash

# OpenClaw Bare-Metal Installer
# Interactive setup for multiple Linux distributions

set -e

echo "=========================================="
echo "    OpenClaw Bare-Metal Installation"
echo "=========================================="
echo "Select your operating system to proceed:"

# List of supported platforms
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
            sudo apt update && sudo apt upgrade -y
            sudo apt install -y curl git build-essential
            # Fetching Node.js 22 LTS
            curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
            sudo apt install -y nodejs
            break
            ;;
        "Arch Linux")
            echo "--> Preparing installation for Arch Linux..."
            # --needed ensures we don't reinstall existing packages
            sudo pacman -Syu --needed base-devel curl git nodejs npm
            break
            ;;
        "Fedora")
            echo "--> Preparing installation for Fedora..."
            sudo dnf update -y
            sudo dnf groupinstall -y "Development Tools"
            sudo dnf install -y curl git nodejs
            break
            ;;
        "CentOS / RHEL")
            echo "--> Preparing installation for RHEL-based system..."
            sudo dnf update -y
            sudo dnf install -y curl git gcc-c++ make
            # NodeSource setup for RHEL
            curl -fsSL https://rpm.nodesource.com/setup_22.x | sudo bash -
            sudo dnf install -y nodejs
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

echo "------------------------------------------"
echo "🔍 Verifying environment..."
node -v
npm -v

# Global CLI Installation
echo "🛠️  Installing OpenClaw CLI and dependencies..."
sudo npm install -g pnpm @openclaw/cli

# OpenClaw Initialization
echo "⚙️  Starting OpenClaw Onboarding..."
openclaw onboard

echo "=========================================="
echo "✅ SUCCESS: OpenClaw is now installed!"
echo "Next steps:"
echo "1. Run 'openclaw gateway start' to begin."
echo "2. Check 'openclaw doctor' for configuration health."
echo "=========================================="
