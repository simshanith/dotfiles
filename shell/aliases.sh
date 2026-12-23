# ~/.aliases
# Shell aliases

# ============================================================
# ls (GNU coreutils: `gls` via Homebrew on macOS, plain `ls` on Linux)
# ============================================================
if command -v gls &>/dev/null; then
    alias ls='gls --color=auto -p -F'
elif ls --version &>/dev/null; then
    alias ls='ls --color=auto -p -F' # GNU ls (Linux); -G here would mean --no-group
else
    alias ls='ls -GFh' # BSD ls (macOS without coreutils)
fi
alias la='ls -A'
alias ll='ls -lh'
alias lla='ll -A'
alias all='lla'

# ============================================================
# Navigation
# ============================================================
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# ============================================================
# Color output
# ============================================================
alias grep='grep --color=auto'
alias rg='rg --smart-case'
alias less='less -R'
alias more='more -R'

# ============================================================
# Safety
# ============================================================
alias please='sudo'

# ============================================================
# Editors
# ============================================================
alias emacs='emacs --no-splash -nw'

# ============================================================
# File utilities
# ============================================================
# Use GNU readlink to determine absolute filepaths
command -v greadlink &>/dev/null && alias realpath='greadlink -f'

# ============================================================
# Git shortcuts (supplements .gitconfig aliases)
# ============================================================
alias g='git'
alias gs='git status -s'
alias gd='git diff'

# ============================================================
# Python
# ============================================================
alias jsontool='python3 -m json.tool'

# ============================================================
# Misc
# ============================================================
# http://xkcd.com/530/
if [[ "$(uname)" == "Darwin" ]]; then
    alias stfu="osascript -e 'set volume output muted true'"
    alias pumpitup="osascript -e 'set volume 10'"
elif command -v wpctl &>/dev/null; then # PipeWire (Pop!_OS / modern Ubuntu)
    alias stfu='wpctl set-mute @DEFAULT_AUDIO_SINK@ 1'
    alias pumpitup='wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 1.0'
fi

# open all merge conflicts or currently changed files in editor
alias fixchanges="git diff --name-only | uniq | xargs \$EDITOR"
