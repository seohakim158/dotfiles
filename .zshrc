# ---------------------------
# Powerlevel10k instant prompt
# ---------------------------
# Must stay close to the top
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ---------------------------
# Path setup
# ---------------------------
export PATH="$HOME/.local/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# ---------------------------
# XDG directories
# ---------------------------
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# Make sure directories exist
mkdir -p "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME"

if [[ -f "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh" ]]; then
    source "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh"
fi

# ---------------------------
# Zsh history in XDG_DATA_HOME
# ---------------------------
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$XDG_DATA_HOME/zsh"
export HISTFILE="$XDG_DATA_HOME/zsh/.zsh_history"
export HISTSIZE=10000
export SAVEHIST=10000

# ---------------------------
# Oh My Zsh
# ---------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Which plugins to load
plugins=(
  git
  zsh-autosuggestions
)

# ---------------------------
# Zsh completion cache (XDG)
# ---------------------------
# Use ~/.cache/zsh for completions instead of home
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
mkdir -p "$ZSH_CACHE_DIR"

# Zsh compinit dump
export ZCOMPDUMP="$ZSH_CACHE_DIR/zcompdump"
export ZSH_COMPDUMP="$ZCOMPDUMP"   # Tell OMZ to use it

autoload -Uz compinit
compinit -C -d "$ZCOMPDUMP"

# ---------------------------
# Oh My Zsh initialization
# ---------------------------
source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run alias.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# To customize prompt, run p10k configure or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

setopt NO_BANG_HIST
alias tq='tmux kill-server && echo "All tmux sessions cleaned up."'
TRAPEXIT() {
  if pgrep tmux >/dev/null 2>&1; then
    if ! tmux list-clients 2>/dev/null | grep -q .; then
      tmux kill-server >/dev/null 2>&1
    fi
  fi
}
alias tq='tmux kill-server'

eval "$(fzf --zsh)"source $(brew --prefix)/share/zsh-history-substring-search/zsh-history-substring-search.zsh
