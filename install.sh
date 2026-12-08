#!/usr/bin/env bash
# install.sh — (re)create every symlink from this repo into $HOME.
#
# Layout mirrors the target, so the repo doubles as the map:
#   ~/.dotfiles/.config/<tool>  ->  ~/.config/<tool>
#   ~/.dotfiles/.zshrc          ->  ~/.zshrc     (and .zprofile, .gitconfig,
#                                                .oh-my-zsh, .qutebrowser)
# To manage a new tool: put its config folder in .config/, run this script.
# Safe to re-run. Refuses to overwrite real files/dirs it doesn't manage.
set -u

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"
mkdir -p "$CONFIG"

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

# Home-level dotfiles (explicit list: repo root also holds README, .gitignore, .git).
for name in .zshrc .zprofile .gitconfig .oh-my-zsh .qutebrowser; do
    link "$DOTFILES/$name" "$HOME/$name"
done

# Everything in .config/ mirrors into ~/.config/ (dotfiles like .DS_Store skipped by the glob).
for src in "$DOTFILES"/.config/*; do
    [[ -e "$src" ]] || continue
    link "$src" "$CONFIG/$(basename "$src")"
done

if (( failures > 0 )); then
    printf '%d destination(s) need manual resolution (see ERROR above).\n' "$failures" >&2
    exit 1
fi
