# ---------------------------
# Powerlevel10k instant prompt (MUST stay first)
# ---------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

typeset -g POWERLEVEL9K_INSTANT_PROMPT=verbose

# ---------------------------
# PATH setup
# ---------------------------
export PATH="$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:/Library/Frameworks/Python.framework/Versions/3.13/bin:$PATH"

# ---------------------------
# XDG directories
# ---------------------------
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_DATA_HOME/zsh"

# ---------------------------
# iTerm2 shell integration
# ---------------------------
[[ -f "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh" ]] && \
  source "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh"

# ---------------------------
# Zsh history
# ---------------------------
export HISTFILE="$XDG_DATA_HOME/zsh/.zsh_history"
export HISTSIZE=10000
export SAVEHIST=10000

setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt EXTENDED_HISTORY
setopt NO_BANG_HIST

# ---------------------------
# Oh My Zsh
# ---------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
)

# ---------------------------
# Completion cache
# ---------------------------
export ZSH_CACHE_DIR="$XDG_CACHE_HOME/zsh"
mkdir -p "$ZSH_CACHE_DIR"

export ZCOMPDUMP="$ZSH_CACHE_DIR/zcompdump"
export ZSH_COMPDUMP="$ZCOMPDUMP"

# ---------------------------
# Oh My Zsh init
# ---------------------------
source "$ZSH/oh-my-zsh.sh"

# ---------------------------
# Powerlevel10k config
# ---------------------------
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# ---------------------------
# Aliases
# ---------------------------

# ---------------------------
# Kill tmux server when last client exits
# ---------------------------
TRAPEXIT() {
  if command -v tmux >/dev/null 2>&1; then
    if pgrep tmux >/dev/null 2>&1; then
      if ! tmux list-clients >/dev/null 2>&1; then
        tmux kill-server >/dev/null 2>&1
      fi
    fi
  fi
}

# ---------------------------
# fzf
# ---------------------------
[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh

# ---------------------------
# zsh-history-substring-search
# ---------------------------
HSS="${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
[[ -f "$HSS" ]] && source "$HSS"

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# ---------------------------
# Auto-start tmux silently
# ---------------------------
if command -v tmux >/dev/null 2>&1 && [[ -z "$TMUX" ]]; then
  exec tmux new-session -A -s main >/dev/null 2>&1
fi
