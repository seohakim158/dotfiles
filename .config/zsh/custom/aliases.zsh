# Typical interactive aliases.
# Oh My Zsh loads $ZSH_CUSTOM/*.zsh after its plugins, so the aliases here
# take precedence over plugin defaults (notably the eza-based ls family).
# Oh My Zsh's git plugin and common-aliases plugin already provide g*, ..,
# ..., -, 1-9, history, etc., so those are deliberately not redefined.

# Navigation
alias home='cd ~'
alias up='cd ..'
alias back='cd -'
alias dl='cd ~/Downloads'
alias dt='cd ~/Desktop'
alias docs='cd ~/Documents'
alias pics='cd ~/Pictures'
alias dev='cd ~/Developer'
alias acad='cd ~/Academics'
alias apps='cd ~/Applications'
alias dot='cd ~/.dotfiles'
alias cfg='cd ~/.config'

# Listing (eza when available; otherwise Oh My Zsh's ls aliases remain)
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first --icons=auto'
  alias l='eza -lh --group-directories-first --icons=auto --git'
  alias ll='eza -lh --group-directories-first --icons=auto --git'
  alias la='eza -lah --group-directories-first --icons=auto --git'
  alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
  alias lta='eza --tree -a --level=2 --group-directories-first --icons=auto'
  alias tree='eza --tree --group-directories-first --icons=auto'
fi

# File operations and inspection
alias cp='cp -iv'
alias mv='mv -iv'
alias ln='ln -iv'
alias rm='rm -i'
alias mkdir='mkdir -p'
alias du='du -h'
alias df='df -h'
alias dush='du -sh .'
alias path='echo "$PATH" | tr ":" "\n"'
alias psa='ps aux'
alias mem='vm_stat'
alias ff='find . -type f -name'
alias untar='tar -xzf'
alias mktar='tar -czf'
if (( $+commands[less] )); then
  alias less='less -R'
fi
if (( $+commands[ping] )); then
  alias ping='ping -c 5'
fi
if (( $+commands[wget] )); then
  alias wget='wget -c'
fi
if (( $+commands[trash] )); then
  alias del='trash'
  alias trm='trash'
fi

# Editors and terminal tools
if (( $+commands[nvim] )); then
  alias vim='nvim'
  alias vi='nvim'
  alias v='nvim'
  alias e='nvim'
fi
if (( $+commands[lazygit] )); then
  alias lg='lazygit'
fi
if (( $+commands[yazi] )); then
  alias y='yazi'
fi
if (( $+commands[btop] )); then
  alias htop='btop'
fi

# Git (extras beyond Oh My Zsh's git plugin; gs deliberately omitted
# because it would shadow Ghostscript)
alias cm='git commit -m'
alias gdiff='git diff'
alias gundo='git reset --soft HEAD~1'
alias gprune='git fetch --prune'
alias glast='git log -1 --stat'

# Python
if (( $+commands[python3] )); then
  alias py='python3'
  alias python='python3'
  alias venv='python3 -m venv'
  alias activate='source .venv/bin/activate'
fi
if (( $+commands[pip3] )); then
  alias pip='pip3'
fi

# Node / npm
if (( $+commands[npm] )); then
  alias ni='npm install'
  alias nu='npm uninstall'
  alias nr='npm run'
  alias ns='npm start'
  alias nb='npm run build'
  alias nd='npm run dev'
  alias nt='npm test'
fi

# Docker (dco, not dc, to avoid shadowing the dc calculator)
if (( $+commands[docker] )); then
  alias dco='docker compose'
  alias dcu='docker compose up'
  alias dcd='docker compose down'
  alias dlogs='docker compose logs -f'
  alias dps='docker ps'
  alias dimg='docker images'
fi

# Kubernetes
if (( $+commands[kubectl] )); then
  alias k='kubectl'
  alias kgp='kubectl get pods'
  alias kgs='kubectl get services'
fi

# Homebrew
if (( $+commands[brew] )); then
  alias brewup='brew update && brew upgrade'
  alias brewl='brew list'
  alias brews='brew services list'
  alias brewc='brew cleanup'
fi

# tmux (session name matches the auto-attach in ~/.zshrc)
alias t='tmux'
alias ta='tmux attach -t main'
alias tl='tmux list-sessions'
alias tn='tmux new-session -s'
alias tk='tmux kill-session -t'

# General shell and macOS
alias c='clear'
alias cls='clear'
alias q='exit'
alias h='history'
alias j='jobs'
alias reload='exec zsh'
alias zshrc='$EDITOR ~/.zshrc'
alias aliases='$EDITOR ~/.config/zsh/custom/aliases.zsh'
alias pubip='curl -s https://api.ipify.org; echo'
alias ports='lsof -iTCP -sTCP:LISTEN -n -P'
alias today='date "+%Y-%m-%d"'
alias now='date "+%Y-%m-%d %H:%M:%S"'
if [[ "$OSTYPE" == darwin* ]]; then
    alias mem='vm_stat'
    alias localip='ipconfig getifaddr en0'
    alias showfiles='defaults write com.apple.finder AppleShowAllFiles -bool true; killall Finder'
    alias hidefiles='defaults write com.apple.finder AppleShowAllFiles -bool false; killall Finder'
    alias flushdns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
    alias sleepdisplay='pmset displaysleepnow'
    alias finder='open -a Finder .'
else
    alias mem='free -h'
    alias localip="hostname -I 2>/dev/null | awk '{print \$1}'"
    (( $+commands[xdg-open] )) && alias open='xdg-open'
fi

# The one helper that cannot be an alias: mkdir -p and enter it.
mkcd() {
  mkdir -p "$1" && cd "$1"
}
