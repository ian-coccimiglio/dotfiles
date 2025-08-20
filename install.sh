#!/usr/bin/env bash
# install.sh - Setup script for dotfiles
# Installs these dotfiles onto a new Linux machine.

set -e # exit when/if script fails

# Define variables
LOCAL_BIN="$HOME/.local/bin"
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# COLORS!
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo "This will install scripts to ~/.local/bin"
echo "Continue? (y/n)"
read -r response
[[ "$response" != "y" ]] && echo "Quitting installation" && exit 1


# Make local binary package
mkdir -p "$LOCAL_BIN"

# Confirmed working
log_info "Starting dotfile installer"

# Check if local binary is on path
if [[ ":$PATH:" != *":$LOCAL_BIN:"* ]]; then
	log_warn ".local/bin is not on PATH"
	echo "Add this to shell config (.zshrc, .bashrc, etc.):"
	echo "export PATH=\"\$HOME/.local/bin:\$PATH\""
fi

log_info "Installing custom scripts..."

declare -A SCRIPTS=(
    ["find_package.py"]="scanenvs"
    ["conda_utils.py"]="condautils"
    # Add more scripts here as they are created
)

INSTALLED_COMMANDS=()

for script in "${!SCRIPTS[@]}"; do
    command_name="${SCRIPTS[$script]}"
    script_path="$DOTFILES_DIR/scripts/$script"
    bin_path="$LOCAL_BIN/$command_name"
    if [ -f "$script_path" ]; then
        [ -L "$bin_path" ] && rm "$bin_path"
        [ -f "$bin_path" ] && rm "$bin_path"
        
        ln -s "$script_path" "$bin_path"
        chmod +x "$script_path"
        
        log_info "✅ $command_name installed"
        INSTALLED_COMMANDS+=("$command_name")
    else
        log_warn "$script_path was not found, skipping"
    fi
done

# Report installed tools
log_info "Installation complete!"
if [ ${#INSTALLED_COMMANDS[@]} -gt 0 ]; then
    log_info "Available commands:"
    for cmd in "${INSTALLED_COMMANDS[@]}"; do
        echo "  - $cmd"
    done
else
    log_warn "No commands were installed (no scripts found)"
fi

if [ -f "$DOTFILES_DIR/shell_exports.sh" ]; then
    log_info "Environment exports available in exports.sh, source it in your shell config with:"
    echo "  source $DOTFILES_DIR/shell_exports.sh"
fi

if [ -f "$DOTFILES_DIR/shell_functions.sh" ]; then
    log_info "Shell functions available in shell_functions.sh, source it in your shell config with:"
    echo "  source $DOTFILES_DIR/shell_functions.sh"
fi

