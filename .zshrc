# PATH
# $HOMEBREW_PREFIX comes from brew shellenv in .zprofile when brew exists.
# Fallbacks: Apple Silicon default on macOS, Linuxbrew on Linux. It stays
# empty when Homebrew is not installed; every use of it below is guarded.
if [[ "$OSTYPE" == darwin* ]]; then
    : ${HOMEBREW_PREFIX:=/opt/homebrew}
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    : ${HOMEBREW_PREFIX:=/home/linuxbrew/.linuxbrew}
fi
# typeset -U path is tied to $PATH (already exported) and deduplicates entries.
typeset -U path
_new_path=("$HOME/.local/bin")
[[ -n $HOMEBREW_PREFIX ]] && _new_path+=("$HOMEBREW_PREFIX/bin")
_new_path+=(/usr/local/bin)
if [[ "$OSTYPE" == darwin* ]]; then
    _new_path+=(
        /Library/Frameworks/Python.framework/Versions/3.13/bin
        "$HOME/Library/Python/3.13/bin"
    )
fi
path=($_new_path $path)
unset _new_path

# tmux: start before anything slow below (compinit, starship, fzf...) so a
# new terminal is inside tmux almost instantly. Each new terminal window
# gets its own session (no -A -s main), so a new Ghostty window is a fresh
# tmux session instead of a second client on an existing one.
# TMUX can be inherited from the launching environment (e.g. a GUI terminal
# started from inside a tmux pane) pointing at a server that is long gone;
# that would make the guard below skip the attach. Validate the socket and
# server pid with builtins only (no forks) and drop the value if it is stale.
if [[ -n $TMUX ]]; then
    _tmux_socket=${TMUX%%,*}
    _tmux_server=${TMUX#*,}
    _tmux_server=${_tmux_server%%,*}
    if [[ ! -S $_tmux_socket ]] || ! kill -0 "$_tmux_server" 2>/dev/null; then
        unset TMUX TERM_PROGRAM
    fi
    unset _tmux_socket _tmux_server
fi
if [[ -z $TMUX ]] && command -v tmux >/dev/null 2>&1; then
    exec tmux new-session >/dev/null 2>&1
fi

# Editor
export EDITOR=nvim VISUAL=nvim

# XDG directories
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$XDG_CACHE_HOME/zsh" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/zsh"

# Completions (no framework: Starship, at end below, is the prompt)
export ZSH_CUSTOM="$XDG_CONFIG_HOME/zsh/custom"
export ZSH_CACHE_DIR="$XDG_CACHE_HOME/zsh"
export ZSH_COMPDUMP="$ZSH_CACHE_DIR/zcompdump-$ZSH_VERSION"
[[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]] && fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")
autoload -Uz compinit add-zsh-hook
compinit -i -d "$ZSH_COMPDUMP"
# Completion behaviour (the subset of styles previously inherited from OMZ)
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors ''
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR"
zstyle '*' single-ignored show

# zsh-autosuggestions (submodule in $ZSH_CUSTOM)
# Autosuggestion colour: explicit gray, instead of the plugin default
# fg=8 (ANSI bright black, whose shade depends on the terminal theme).
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#808080'
source "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"

# History (SHARE_HISTORY implies incremental append + importing from other
# shells, and HIST_IGNORE_ALL_DUPS supersedes HIST_IGNORE_DUPS)
HISTFILE="$XDG_DATA_HOME/zsh/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt EXTENDED_HISTORY SHARE_HISTORY NO_BANG_HIST HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS

_hist_word() {
  local cmd="$1" w
  local -a words
  setopt localoptions shwordsplit noglob
  words=($cmd)
  w=${words[1]:-}
  [[ $w == "(("* ]] && { print -r -- '(('; return; }
  while [[ $w == "("* ]]; do w=${w#"("}; words[1]=$w; done
  w=${w//\'/}; w=${w//\"/}
  while [[ $w == *=* ]]; do
    case $w in (*'$('*|*'`'*) print -r -- '$('; return;; esac
    words[1]=(); w=${words[1]:-}; w=${w//\'/}; w=${w//\"/}
  done
  while [[ $w == (sudo|doas|command|builtin|exec|env|time|nice|noglob|nohup|stdbuf) ]]; do
    words[1]=(); w=${words[1]:-}
    while [[ $w == -* || $w == *=* ]]; do words[1]=(); w=${words[1]:-}; done
    w=${w//\'/}; w=${w//\"/}
  done
  while [[ $w == "("* ]]; do w=${w#"("}; done
  while [[ -n $w ]]; do
    case ${w[-1]} in (';'|'|'|'&'|')') w=${w[1,-2]}; continue ;; esac
    if [[ $w == *\\ ]]; then w=${w%?}; else break; fi
  done
  print -r -- "$w"
}
zshaddhistory() {
  local w p; w=$(_hist_word "$1")
  case $w in ""|"(("*|*"()"|'$'*|*'`'*|*'*'*|*'?'*|*'['*) return 0;; esac
  if [[ $w == */* ]]; then p=$w; [[ $p == "~/"* ]] && p="$HOME/${p[3,-1]}"; [[ -e $p ]] && return 0 || return 1; fi
  whence -w "$w" >/dev/null 2>&1
}
clean_invalid_history() {
  local apply=0; [[ $1 == --apply ]] && apply=1
  local hist=${HISTFILE:-$HOME/.local/share/zsh/.zsh_history}
  local backup="${hist}.bak.$(date +%Y%m%d%H%M%S)"
  local -a kept dropped entries
  local -a keep_words=(yabai mas displayplacer qutebrowser phosphor lunar goose exec-and-forget macshot spotify)  # formerly-valid names from dry-run
  local entry="" cmd w line first=1
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $first == 0 && $line == ": "[0-9]*":"[0-9]*";"* ]]; then
      entries+=("$entry"); entry=$line
    elif [[ $first == 1 ]]; then
      entry=$line
    else
      entry+=$'\n'"$line"
    fi
    first=0
  done < "$hist"
  [[ -n $entry ]] && entries+=("$entry")
  for entry in "${entries[@]}"; do
    case $entry in (": "[0-9]*":"[0-9]*";"*) cmd=${entry#*;} ;; (*) cmd=$entry ;; esac
    w=$(_hist_word "$cmd")
    case $w in
      ""|"(("*|*"()"|'$'*|*'`'*|*'*'*|*'?'*|*'['*|*/*|"#"*) kept+=("$entry"); continue ;;
    esac
    (( ${keep_words[(I)$w]} )) && { kept+=("$entry"); continue; }
    if whence -w "$w" >/dev/null 2>&1; then kept+=("$entry"); else dropped+=("$entry"); fi
  done
  print -r -- "entries=${#entries[@]} keep=${#kept[@]} drop=${#dropped[@]}"
  print -r -- "--- WOULD DROP ---"
  print -l -- "${dropped[@]}"
  if (( apply )); then
    cp "$hist" "$backup"
    printf '%s\n' "${kept[@]}" > "$hist.tmp" && mv "$hist.tmp" "$hist"
    print -r -- "applied; backup: $backup"
  else
    print -r -- "(dry-run: nothing written)"
  fi
}

# history-substring-search: brew first, then the common Linux package
# locations (Debian/Ubuntu, Arch, Fedora).
for _f in \
    "$HOMEBREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh" \
    /usr/share/zsh-history-substring-search/zsh-history-substring-search.zsh \
    /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh; do
    [[ -f $_f ]] && { source "$_f"; break; }
done
unset _f

# Key bindings: vi mode (^? already deletes in viins by default; only vicmd needs it)
# KEYTIMEOUT=1 (10ms) keeps the switch between insert and command mode snappy.
KEYTIMEOUT=1
bindkey -v
bindkey -M vicmd '^?' backward-delete-char
if (( ${+widgets[history-substring-search-up]} )); then
    bindkey -M viins '^[[A' history-substring-search-up
    bindkey -M viins '^[[B' history-substring-search-down
fi

# fzf: key bindings (Ctrl-R/T, Alt-C) and ** tab completion. Source it after
# `bindkey -v` above so completion.zsh's plain `bindkey '^I' fzf-completion`
# lands in viins (by then the default keymap) instead of emacs;
# key-bindings.zsh binds emacs/vicmd/viins explicitly either way.
# Locations vary by install method: Homebrew, Arch/Fedora (/usr/share/fzf),
# Debian/Ubuntu (examples dir under /usr/share/doc).
fzf_shell=""
for _d in \
    "$HOMEBREW_PREFIX/opt/fzf/shell" \
    /usr/share/fzf/shell \
    /usr/share/fzf \
    /usr/share/doc/fzf/examples; do
    if [[ -f "$_d/key-bindings.zsh" ]]; then
        fzf_shell=$_d
        break
    fi
done
if [[ -n $fzf_shell ]]; then
    [[ -f "$fzf_shell/key-bindings.zsh" ]] && source "$fzf_shell/key-bindings.zsh"
    [[ -f "$fzf_shell/completion.zsh" ]] && source "$fzf_shell/completion.zsh"
fi
unset fzf_shell _d

# fzf-cd-widget: upstream binds Alt-C (Option-C), which this terminal
# cannot deliver (Option-C types ç rather than Meta-C), so move it to
# Ctrl-O (unused in viins/vicmd; only emacs loses accept-line-and-down-history).
if (( ${+widgets[fzf-cd-widget]} )); then
    bindkey -M emacs -r '\ec'
    bindkey -M vicmd -r '\ec'
    bindkey -M viins -r '\ec'
    bindkey -M emacs '^O' fzf-cd-widget
    bindkey -M vicmd '^O' fzf-cd-widget
    bindkey -M viins '^O' fzf-cd-widget
fi

# pay-respects (official prebuilt binary in ~/.local/bin): after a failed
# or mistyped command, `f` suggests fixes and runs one; also registers
# command_not_found_handler and Ctrl-X Ctrl-X inline fixing. The generated
# init binds '^X^X' in the default keymap, so source it after `bindkey -v`
# above to land in viins.
if command -v pay-respects >/dev/null 2>&1; then
    eval "$(pay-respects zsh)"
fi

# Cursor: steady block (\e[2 q) in insert and command modes.
# Hooked alongside Starship's zle widgets rather than replacing them.
# add-zle-hook-widget ships with zsh, but it is only auto-loaded by some
# plugins (e.g. syntax highlighting), so check fpath before using it.
_set_block_cursor() { echo -ne '\e[2 q'; }
zle -N _set_block_cursor
_zle_hook=0
for _d in $fpath; do
    [[ -f "$_d/add-zle-hook-widget" ]] && { _zle_hook=1; break; }
done
if (( _zle_hook )); then
    autoload -Uz add-zle-hook-widget
    add-zle-hook-widget zle-line-init _set_block_cursor
    add-zle-hook-widget zle-keymap-select _set_block_cursor
fi
unset _zle_hook _d

# Syntax highlighting: must be sourced after zsh-autosuggestions
# (Oh My Zsh, above) and history-substring-search. It hooks
# zle-line-pre-redraw and, via ZSH_HIGHLIGHT_VERSION, makes
# history-substring-search drop its dummy _zsh_highlight hooks, so the
# former dummy-clearing workaround is no longer needed. Brew or distro package.
for _f in \
    "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    [[ -f $_f ]] && { source "$_f"; break; }
done
unset _f

# zoxide: replaces autojump. Provides z/zi frecency jumping; its chpwd
# hook records visited directories. Initialized near the end of the config,
# per its doctor check — it only adds that chpwd hook and the z/zi
# functions (no ZLE widget wrapping), so it does not disturb the
# zle-line-pre-redraw highlighting above. The autojump database was
# migrated with `zoxide import autojump`.
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi

# Starship prompt: minimal config in $XDG_CONFIG_HOME/starship/starship.toml
# (one folder per tool, pointed to by STARSHIP_CONFIG below; Starship has no
# folder convention of its own). Directory, git branch/status, virtualenv, ❯.
# Initialised last, after
# syntax highlighting above, so it owns PROMPT and its zle-keymap-select
# wrapper preserves the block-cursor hook registered above.
export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/starship.toml"
eval "$(starship init zsh)"

# Blank line between prompts, but not before the first: Starship's
# add_newline prints one before every prompt including the first, so
# print the separator in precmd instead (add_newline stays false in
# starship.toml). Registered after Starship's precmd, which has already
# captured $?, so this print does not affect the ❯ colour.
# pay-respects' command-not-found handler already prints a blank line
# after its error, so suppress our separator for that prompt only
# (otherwise command-not-found gets two blank lines, others one).
# The handler runs in a subshell and masks the exit status to 0, so
# detect cnf here in the parent shell from history instead (see hook).
# Likewise suppress after clear/reset, which home the cursor: the
# prompt then stays on line 1 of the freshly cleared screen instead
# of leaving a blank line above it.
_starship_pay_respects_cnf=0
if (( $+functions[command_not_found_handler] )) && [[ ${functions[command_not_found_handler]} == *__pr_base* ]]; then
    _starship_pay_respects_cnf=1
fi
_starship_first_prompt=1
_starship_blank_between_prompts() {
    # Only while Starship owns PROMPT: if the theme is switched
    # in-session (e.g. Spaceship via omz), our separator must not
    # stack with the new theme's own blank line.
    [[ $PROMPT == *starship* ]] || return 0
    if (( _starship_first_prompt )); then
        _starship_first_prompt=0
        return 0
    fi
    local last_cmd segment w sw cw i
    local -a words seg_words
    setopt localoptions shwordsplit noglob
    last_cmd=$(fc -ln -1 2>/dev/null)
    words=($last_cmd)
    w=${words[1]:-}
    while [[ $w == *=* ]]; do
        words[1]=()
        w=${words[1]:-}
    done
    while [[ $w == "("* ]]; do
        w=${w#"("}
    done
    # cnf: if the last command's first word (after any VAR=val
    # assignments) is a bare name that resolves to nothing via whence,
    # it failed with command-not-found and pay-respects already
    # printed the blank line.
    if (( _starship_pay_respects_cnf )) && [[ -n $w && $w != */* && $w != (sudo|doas|command|env|time|nice|noglob) ]] && ! whence -w $w >/dev/null 2>&1; then
        return 0
    fi
    # clear/reset: if the last command segment's effective command
    # (after assignments and transparent prefixes like command/env)
    # is clear or reset, the screen was just homed.
    segment=${last_cmd##*[;|&]}
    seg_words=($segment)
    sw=${seg_words[1]:-}
    while [[ $sw == *=* ]]; do
        seg_words[1]=()
        sw=${seg_words[1]:-}
    done
    while [[ $sw == "("* ]]; do
        sw=${sw#"("}
    done
    cw=$sw
    i=1
    while [[ $cw == (command|builtin|exec|env|sudo|doas|nice|time|noglob) ]]; do
        (( i++ ))
        cw=${seg_words[i]:-}
        while [[ $cw == -* || $cw == *=* ]]; do
            (( i++ ))
            cw=${seg_words[i]:-}
        done
    done
    if [[ $cw == (clear|reset) ]]; then
        return 0
    fi
    print
}
add-zsh-hook precmd _starship_blank_between_prompts

# iTerm2 shell integration (macOS app): marks, badges, command status.
# Sourced late so its precmd runs after Starship has captured $?.
if [[ $TERM_PROGRAM == iTerm.app && -f "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh" ]]; then
    source "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh"
fi

# tmux exit cleanup (auto-start lives at the top of this file)
TRAPEXIT() {
    # No clients attached: shut the server down (silent no-op if tmux is absent/stopped).
    tmux list-clients >/dev/null 2>&1 || tmux kill-server >/dev/null 2>&1
}
