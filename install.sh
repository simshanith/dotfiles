#!/bin/bash
# Dotfiles bootstrap — macOS (Apple Silicon) or Debian-family Linux (Pop!_OS /
# Ubuntu), zsh. Idempotent; safe to re-run. State is managed by chezmoi (+ mise).
#
# Three ways to run, all supported:
#   - Already cloned (or via Coder, which clones then runs this script):
#         ~/.dotfiles/install.sh        # uses this script's own dir as the repo
#   - Remote one-liner on a fresh machine (self-clones to ~/.dotfiles):
#         bash -c "$(curl -fsSL https://raw.githubusercontent.com/simshanith/dotfiles/main/install.sh)"
#
# Linux needs sudo for the system layer (apt, snap, chsh). Set DOTFILES_NO_SUDO=1
# to skip that layer (e.g. no admin rights); chezmoi + mise still install.
set -euo pipefail

REPO="${DOTFILES_REPO:-https://github.com/simshanith/dotfiles.git}"
OS="$(uname -s)"

# Locate the repo. Prefer the directory this script lives in — that handles a
# normal clone AND Coder (which clones to its own path, e.g. ~/dotfiles, then
# runs the install script from there). When piped via curl|bash there's no
# script file, so fall back to ~/.dotfiles and self-clone below.
if src="${BASH_SOURCE[0]:-}" && [ -n "$src" ] && [ -f "$src" ]; then
    DOTFILES="$(cd "$(dirname "$src")" && pwd)"
else
    DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
fi

echo "=== Dotfiles Installation ($OS) ==="
echo "Source: $DOTFILES"

can_sudo() { [ "${DOTFILES_NO_SUDO:-}" != 1 ] && command -v sudo &>/dev/null; }

# 1. Platform prerequisites — enough to get `git` for the clone step.
case "$OS" in
Darwin)
    # Homebrew — GUI apps, shells, terminfo. Its installer also pulls in the
    # Xcode Command Line Tools, which is how a truly fresh Mac gets `git`.
    if ! command -v brew &>/dev/null; then
        echo "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
    ;;
Linux)
    if ! command -v git &>/dev/null && can_sudo && command -v apt-get &>/dev/null; then
        sudo apt-get update && sudo apt-get install -y git curl
    fi
    ;;
esac

# 2. Clone the repo if it isn't already present (the curl|bash path). When this
#    script was run from a checkout, the repo is obviously already here.
if [ ! -f "$DOTFILES/install.sh" ]; then
    echo "Cloning $REPO -> $DOTFILES ..."
    if [ "$OS" = Darwin ]; then command -v git &>/dev/null || xcode-select --install || true; fi
    git clone "$REPO" "$DOTFILES"
fi

# 3. System packages — shells, terminfo, GUI apps, things mise can't provide.
#    The CLI toolchain itself lives in mise (see Brewfile / Aptfile headers).
case "$OS" in
Darwin)
    echo "Installing Homebrew packages..."
    brew bundle --file="$DOTFILES/Brewfile" || true
    ;;
Linux)
    if ! can_sudo; then
        echo "Skipping system packages (no sudo / DOTFILES_NO_SUDO=1)."
    else
        if command -v apt-get &>/dev/null; then
            echo "Installing apt packages (Aptfile)..."
            # shellcheck disable=SC2046  # word-splitting the package list is the point
            sudo apt-get install -y $(sed 's/#.*//' "$DOTFILES/Aptfile")
        else
            echo "No apt-get: install the packages in Aptfile with your package manager." >&2
        fi
        # Emacs 30+ (config uses 30 built-ins; Ubuntu 24.04 apt is 29.x).
        if ! command -v emacs &>/dev/null && [ ! -x /snap/bin/emacs ] && command -v snap &>/dev/null; then
            echo "Installing Emacs (snap, classic)..."
            sudo snap install emacs --classic
        fi
        # Login shell -> zsh (macOS already defaults to zsh).
        zsh_bin="$(command -v zsh || true)"
        if [ -n "$zsh_bin" ] && [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_bin" ]; then
            echo "Setting login shell to $zsh_bin..."
            sudo chsh -s "$zsh_bin" "$USER"
        fi
    fi
    ;;
esac

# 4. mise — standalone install (https://mise.run) to ~/.local/bin/mise, not
#    brew, so it self-updates via `mise self-update` and stays off brew's
#    upgrade cycle. Skipped when already present.
export PATH="$HOME/.local/bin:$PATH"
if ! command -v mise &>/dev/null; then
    echo "Installing mise..."
    curl -fsSL https://mise.run | sh
fi

# 5. chezmoi takes over: symlink dotfiles, render templates, run run_once_ scripts.
#    Bootstrap chicken-and-egg: chezmoi is in the mise baseline, but that baseline
#    (~/.config/mise/conf.d/fresh.toml) isn't symlinked until chezmoi applies. So
#    run chezmoi on-demand via `mise exec` for the first apply. First run prompts
#    for name/email/work/machine (see .chezmoi.toml.tmpl); sourceDir is recorded
#    as $DOTFILES, so this works from any clone location.
eval "$(mise activate bash)"
mise exec chezmoi@latest -- chezmoi init --source="$DOTFILES" --apply

# 6. Now the mise baseline IS in place — install the full toolchain (node, rust,
#    starship, chezmoi itself, ...). Subsequent updates: `mise install` / `mise up`.
mise install -y

# 7. Re-apply now that the toolchain exists: some templates gate on installed
#    tools (e.g. dot_gitconfig's gh credential helper checks `mise which gh`).
mise exec chezmoi@latest -- chezmoi apply

echo ""
echo "=== Done! ==="
echo "Restart shell:  exec zsh"
echo "Verify:         chezmoi status   (should be empty)"
