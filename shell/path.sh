# ~/.path
# PATH configuration (macOS + Linux)

# ============================================================
# Homebrew (Apple Silicon: /opt/homebrew, Intel: /usr/local, Linuxbrew)
# ============================================================
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x "$_brew" ]] && { eval "$("$_brew" shellenv)"; break; }
done
unset _brew

# ============================================================
# Linux system dirs zsh misses (it doesn't read /etc/profile.d)
# ============================================================
[[ -d /snap/bin && ":$PATH:" != *":/snap/bin:"* ]] && export PATH="$PATH:/snap/bin"
[[ -d /usr/games && ":$PATH:" != *":/usr/games:"* ]] && export PATH="$PATH:/usr/games"  # fortune, cowsay

# ============================================================
# User binaries
# ============================================================
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/bin:$PATH"
[[ -d "$HOME/.opencode/bin" ]] && export PATH="$HOME/.opencode/bin:$PATH"  # opencode curl installer

# ============================================================
# Language-specific
# ============================================================
# Go
[[ -d "$HOME/go/bin" ]] && export PATH="$HOME/go/bin:$PATH"

# Mise shims (non-interactive shell support; mise activate handles interactive)
[[ -d "$HOME/.local/share/mise/shims" ]] && export PATH="$HOME/.local/share/mise/shims:$PATH"

# ============================================================
# Container tools
# ============================================================
# Rancher Desktop
[[ -d "$HOME/.rd/bin" ]] && export PATH="$HOME/.rd/bin:$PATH"
