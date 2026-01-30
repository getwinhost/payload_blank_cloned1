#!/bin/bash

# Check for required git-related CLI tools

echo "Checking required CLI tools..."

# Check git
if ! command -v git >/dev/null 2>&1; then
    echo "❌ git is not installed"
    echo "   Install: https://git-scm.com/downloads"
    exit 1
fi
echo "✅ git: $(git --version)"

# Check gh (GitHub CLI)
if ! command -v gh >/dev/null 2>&1; then
    echo "❌ gh (GitHub CLI) is not installed"
    echo "   Install: https://cli.github.com/"
    exit 1
fi
echo "✅ gh: $(gh --version)"

echo ""
echo "All required CLI tools are installed."
