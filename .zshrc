# PATH
# $HOMEBREW_PREFIX comes from brew shellenv (/etc/zprofile); default is Apple Silicon.
: ${HOMEBREW_PREFIX:=/opt/homebrew}
# typeset -U path is tied to $PATH (already exported) and deduplicates entries.
typeset -U path
path=(
    "$HOME/.local/bin"
    /usr/local/bin
    "$HOMEBREW_PREFIX/bin"
    /Library/Frameworks/Python.framework/Versions/3.13/bin
    "$HOME/Library/Python/3.13/bin"
    $path
    "$HOME/.lmstudio/bin"
)

# Editor
export EDITOR=nvim VISUAL=nvim

# XDG directories
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$XDG_CACHE_HOME/zsh" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME/zsh"

# Oh My Zsh (no theme: Starship, at end below, is the prompt)
export ZSH="$HOME/.oh-my-zsh"
plugins=(git zsh-autosuggestions)
# Autosuggestion colour: explicit gray, instead of the plugin default
# fg=8 (ANSI bright black, whose shade depends on the terminal theme).
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#808080'
export ZSH_CACHE_DIR="$XDG_CACHE_HOME/zsh"
export ZSH_COMPDUMP="$ZSH_CACHE_DIR/zcompdump-$ZSH_VERSION"
[[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]] && fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")
source "$ZSH/oh-my-zsh.sh"

# History (after Oh My Zsh, which otherwise overrides HISTSIZE; SHARE_HISTORY
# implies incremental append + importing from other shells, and
# HIST_IGNORE_ALL_DUPS supersedes HIST_IGNORE_DUPS)
HISTFILE="$XDG_DATA_HOME/zsh/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt EXTENDED_HISTORY SHARE_HISTORY NO_BANG_HIST HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS

# Integrations
[[ -f "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh" ]] && source "$XDG_CONFIG_HOME/iterm2/.iterm2_shell_integration.zsh"

history_substring_search="$HOMEBREW_PREFIX/share/zsh-history-substring-search/zsh-history-substring-search.zsh"
[[ -f "$history_substring_search" ]] && source "$history_substring_search"
unset history_substring_search

# Key bindings: vi mode (^? already deletes in viins by default; only vicmd needs it)
bindkey -v
bindkey -M vicmd '^?' backward-delete-char
if (( ${+widgets[history-substring-search-up]} )); then
    bindkey -M viins '^[[A' history-substring-search-up
    bindkey -M viins '^[[B' history-substring-search-down
fi

# fzf (Homebrew; the upstream installer's ~/.fzf.zsh does not exist here):
# key bindings (Ctrl-R/T, Alt-C) and ** tab completion. Sourced after
# `bindkey -v` above so completion.zsh's plain `bindkey '^I' fzf-completion`
# lands in viins (by then the default keymap) instead of emacs;
# key-bindings.zsh binds emacs/vicmd/viins explicitly either way.
fzf_shell="$HOMEBREW_PREFIX/opt/fzf/shell"
[[ -f "$fzf_shell/key-bindings.zsh" ]] && source "$fzf_shell/key-bindings.zsh"
[[ -f "$fzf_shell/completion.zsh" ]] && source "$fzf_shell/completion.zsh"
unset fzf_shell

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
_set_block_cursor() { echo -ne '\e[2 q'; }
zle -N _set_block_cursor
add-zle-hook-widget zle-line-init _set_block_cursor
add-zle-hook-widget zle-keymap-select _set_block_cursor

# Syntax highlighting: must be sourced after zsh-autosuggestions
# (Oh My Zsh, above) and history-substring-search. It hooks
# zle-line-pre-redraw and, via ZSH_HIGHLIGHT_VERSION, makes
# history-substring-search drop its dummy _zsh_highlight hooks, so the
# former dummy-clearing workaround is no longer needed. Brew-installed,
# like history-substring-search above.
syntax_highlighting="$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
[[ -f "$syntax_highlighting" ]] && source "$syntax_highlighting"
unset syntax_highlighting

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

# tmux
TRAPEXIT() {
    # No clients attached: shut the server down (silent no-op if tmux is absent/stopped).
    tmux list-clients >/dev/null 2>&1 || tmux kill-server >/dev/null 2>&1
}

if command -v tmux >/dev/null 2>&1 && [[ -z "$TMUX" ]]; then
    exec tmux new-session -A -s main >/dev/null 2>&1
fi
