#!/usr/bin/env bash
# =============================================================================
# dotfiles/install.sh
# Run this on any new machine: bash <(curl -fsSL https://raw.githubusercontent.com/stefanfisk/dotfiles/main/install.sh)
# or after cloning: cd dotfiles && ./install.sh
# =============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info()    { echo -e "\033[0;34m[info]\033[0m  $*"; }
success() { echo -e "\033[0;32m[ok]\033[0m    $*"; }
error()   { echo -e "\033[0;31m[error]\033[0m $*"; }

# -----------------------------------------------------------------------------
# 1. Clone repo if running via curl (bootstrapping)
# -----------------------------------------------------------------------------
if [[ ! -f "$DOTFILES_DIR/install.sh" ]]; then
  info "Cloning dotfiles…"
  git clone https://github.com/stefanfisk/dotfiles.git "$HOME/.dotfiles"
  cd "$HOME/.dotfiles"
  DOTFILES_DIR="$HOME/.dotfiles"
fi

# -----------------------------------------------------------------------------
# 2. Symlink shell files
#
# Strategy: preflight checks all symlinks first and aborts on any conflict.
# Nothing is written until every check passes. No automatic backups —
# resolve conflicts manually so you stay in control of what gets overwritten.
# -----------------------------------------------------------------------------

SYMLINKS=(
  "$DOTFILES_DIR/shell/.zshrc:$HOME/.zshrc"
  "$DOTFILES_DIR/shell/.bashrc:$HOME/.bashrc"
  "$DOTFILES_DIR/shell/.aliases:$HOME/.aliases"
  "$DOTFILES_DIR/shell/.exports:$HOME/.exports"
  "$DOTFILES_DIR/shell/.functions:$HOME/.functions"
  "$DOTFILES_DIR/git/.gitconfig:$HOME/.gitconfig"
  "$DOTFILES_DIR/git/.gitignore_global:$HOME/.gitignore_global"
  "$DOTFILES_DIR/starship/starship.toml:$HOME/.config/starship.toml"
)

# Preflight: check all destinations before writing anything
ERRORS=()
for pair in "${SYMLINKS[@]}"; do
  src="${pair%%:*}"
  dst="${pair##*:}"

  if [[ -L "$dst" ]]; then
    current="$(readlink "$dst")"
    if [[ "$current" != "$src" ]]; then
      ERRORS+=("Symlink exists but points elsewhere: $dst → $current")
    fi
  elif [[ -e "$dst" ]]; then
    ERRORS+=("File already exists (not a symlink): $dst")
  fi
done

if [[ ${#ERRORS[@]} -gt 0 ]]; then
  error "Preflight failed — resolve these conflicts manually before re-running:"
  for e in "${ERRORS[@]}"; do
    echo "  • $e"
  done
  exit 1
fi

# All clear — create symlinks
mkdir -p "$HOME/.config"
for pair in "${SYMLINKS[@]}"; do
  src="${pair%%:*}"
  dst="${pair##*:}"
  if [[ -L "$dst" ]]; then
    success "Already linked: $dst"
  else
    ln -sfn "$src" "$dst"
    success "Linked: $dst"
  fi
done

# -----------------------------------------------------------------------------
# 3. Install Starship prompt (user-local, no sudo)
# -----------------------------------------------------------------------------
if ! command -v starship &>/dev/null; then
  info "Installing Starship prompt…"
  mkdir -p "$HOME/.local/bin"
  curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir "$HOME/.local/bin"
  success "Starship installed to ~/.local/bin"
else
  success "Starship already installed ($(starship --version))"
fi

# -----------------------------------------------------------------------------
# 4. Install zsh plugins (via git, no plugin manager needed)
# -----------------------------------------------------------------------------
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.zsh}"
mkdir -p "$ZSH_CUSTOM"

clone_or_pull() {
  local repo="$1" dest="$2"
  if [[ -d "$dest/.git" ]]; then
    git -C "$dest" pull --quiet && success "Updated $(basename $dest)"
  else
    git clone --depth 1 --quiet "$repo" "$dest" && success "Cloned $(basename $dest)"
  fi
}

clone_or_pull https://github.com/zsh-users/zsh-autosuggestions    "$ZSH_CUSTOM/zsh-autosuggestions"
clone_or_pull https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/zsh-syntax-highlighting"
clone_or_pull https://github.com/zsh-users/zsh-completions         "$ZSH_CUSTOM/zsh-completions"

echo ""
success "dotfiles install complete! Start a new shell or run: source ~/.zshrc"
