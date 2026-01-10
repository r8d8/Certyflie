#!/bin/bash
# GNAT Community Installation Helper Script
# This script helps install GNAT Community ARM ELF toolchain

set -e

GNAT_VERSION="2021"
GNAT_INSTALL_DIR="/opt/GNAT/${GNAT_VERSION}"
GNAT_ARCHIVE=""

echo "=========================================="
echo "GNAT Community ARM ELF Installation Helper"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
   echo "Please do not run as root. Use sudo when prompted."
   exit 1
fi

echo "This script will help you install GNAT Community ARM ELF toolchain."
echo ""
echo "You need to:"
echo "1. Download GNAT Community 2021 ARM ELF from:"
echo "   https://www.adacore.com/download"
echo "   (Look for: GNAT Community 2021 (20210519) for arm-elf hosted on x86_64-linux)"
echo ""
echo "2. Place the downloaded file in this directory"
echo ""

# Find GNAT archive
GNAT_FILES=(gnat-*-arm-elf-linux64-bin.tar.gz gnat-*-arm-elf-linux64.tar.gz)
for pattern in "${GNAT_FILES[@]}"; do
    if ls $pattern 1> /dev/null 2>&1; then
        GNAT_ARCHIVE=$(ls $pattern | head -n1)
        break
    fi
done

if [ -z "$GNAT_ARCHIVE" ]; then
    echo "ERROR: GNAT archive not found in current directory."
    echo "Please download and place it here, then run this script again."
    exit 1
fi

echo "Found GNAT archive: $GNAT_ARCHIVE"
echo ""

# Check if already installed
if [ -d "$GNAT_INSTALL_DIR" ] && [ -f "$GNAT_INSTALL_DIR/bin/arm-eabi-gcc" ]; then
    echo "GNAT appears to be already installed at $GNAT_INSTALL_DIR"
    read -p "Reinstall? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Installation cancelled."
        exit 0
    fi
    sudo rm -rf "$GNAT_INSTALL_DIR"
fi

echo "Installing GNAT to $GNAT_INSTALL_DIR..."
sudo mkdir -p "$GNAT_INSTALL_DIR"

echo "Extracting archive..."
sudo tar -xzf "$GNAT_ARCHIVE" -C "$GNAT_INSTALL_DIR" --strip-components=1

echo "Setting permissions..."
sudo chown -R $USER:$USER "$GNAT_INSTALL_DIR"

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "GNAT installed to: $GNAT_INSTALL_DIR"
echo ""
echo "Verify installation:"
echo "  $GNAT_INSTALL_DIR/bin/arm-eabi-gcc --version"
echo ""
echo "The PATH is already configured in the container."
echo "Restart your terminal or reload the devcontainer."
echo ""
