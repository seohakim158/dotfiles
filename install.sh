#!/usr/bin/env bash
# install.sh — (re)create every symlink from this repo into $HOME.
#
# Layout mirrors the target, so the repo doubles as the map:
#   ~/.dotfiles/.config/<tool>  ->  ~/.config/<tool>
#   ~/.dotfiles/.zshrc          ->  ~/.zshrc     (and .zprofile, .gitconfig,
#                                                .oh-my-zsh, .qutebrowser,
#                                                wm-swap.sh)
# To manage a new tool: put its config folder in .config/, run this script.
# Safe to re-run. Refuses to overwrite real files/dirs it doesn't manage.
# Works on macOS and Linux: macOS-only tools are skipped on Linux.
set -u

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"
mkdir -p "$CONFIG"

# Home-level dotfiles (explicit list: repo root also holds README, .gitignore, .git).
HOME_FILES=(.zshrc .zprofile .gitconfig .npmrc .oh-my-zsh .qutebrowser)

# macOS-only entries, never linked on Linux.
# wm-swap.sh drives AeroSpace/Rift; .look is Look.app; spicetify's config has
# macOS Spotify paths (works on Linux, but needs its own config there).
MACOS_ONLY_HOME=(wm-swap.sh)
MACOS_ONLY_CONFIG=(aerospace borders karabiner linearmouse rift riftborders sketchybar spicetify)

MACOS=0
[[ "$(uname -s)" == Darwin ]] && MACOS=1

# A fresh clone has empty submodules (oh-my-zsh, zsh-autosuggestions, tmux
# plugins); populate them so the shell config works right after this script.
if [[ -d "$DOTFILES/.git" ]] && command -v git >/dev/null 2>&1; then
    git -C "$DOTFILES" submodule update --init --recursive --quiet 2>/dev/null \
        || printf 'warn: submodule init failed; run: git -C %s submodule update --init --recursive\n' "$DOTFILES" >&2
fi

failures=0

link() {
    local src="$1" dest="$2"
    if [[ ! -e "$src" ]]; then
        printf 'skip  missing %s\n' "$src"
        return 0
    fi
    if [[ -L "$dest" ]]; then
        if [[ "$(readlink "$dest")" == "$src" ]]; then
            printf 'ok    %s\n' "$dest"
            return 0
        fi
        ln -sfn "$src" "$dest"
        printf 'fixed %s -> %s\n' "$dest" "$src"
    elif [[ -e "$dest" ]]; then
        printf 'ERROR %s exists and is not a symlink — move it into %s manually, then re-run\n' "$dest" "$DOTFILES" >&2
        failures=$((failures + 1))
    else
        ln -s "$src" "$dest"
        printf 'link  %s -> %s\n' "$dest" "$src"
    fi
}

for name in "${HOME_FILES[@]}"; do
    link "$DOTFILES/$name" "$HOME/$name"
done
if (( MACOS )); then
    for name in "${MACOS_ONLY_HOME[@]}"; do
        link "$DOTFILES/$name" "$HOME/$name"
    done
fi

# Individual files inside tool dirs that are mostly runtime state (sessions,
# sqlite, logs…) and therefore not managed as a whole. Only these files are
# linked; everything else stays in $HOME untouched.
for name in config.toml keybindings.json; do
    mkdir -p "$HOME/.codex"
    link "$DOTFILES/.codex/$name" "$HOME/.codex/$name"
done

# Everything in .config/ mirrors into ~/.config/ (dotfiles like .DS_Store
# skipped by the glob); macOS-only tools are skipped when not on macOS.
for src in "$DOTFILES"/.config/*; do
    [[ -e "$src" ]] || continue
    name="$(basename "$src")"
    if (( ! MACOS )); then
        skip=0
        for only in "${MACOS_ONLY_CONFIG[@]}"; do
            [[ "$name" == "$only" ]] && { skip=1; break; }
        done
        if (( skip )); then
            printf 'skip  %s (macOS-only)\n' "$name"
            continue
        fi
    fi
    link "$src" "$CONFIG/$name"
done

# Look: canonical config lives in .config/look (its LOOK_CONFIG_PATH);
# ~/.look is kept as a compat symlink to the same place (macOS app).
if (( MACOS )); then
    link "$DOTFILES/.config/look" "$HOME/.look"
fi

if (( failures > 0 )); then
    printf '%d destination(s) need manual resolution (see ERROR above).\n' "$failures" >&2
    exit 1
fi
