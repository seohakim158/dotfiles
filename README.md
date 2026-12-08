# dotfiles
macOS system dotfiles

This is the private repo to store my macOS system dotfiles.

## Install / layout

The repo mirrors `$HOME`, so it doubles as the map of what is managed:

- `.config/<tool>` → `~/.config/<tool>` (aerospace, borders, btop, fastfetch,
  iterm2, karabiner, leaderkey, linearmouse, mpd, nvim, ollama, opencode,
  sketchybar, starship, tmux, yazi, …) — most tools natively use `$XDG_CONFIG_HOME`
- `.zshrc`, `.zprofile`, `.gitconfig`, `.oh-my-zsh`, `.qutebrowser` → `$HOME`

Clone to `~/.dotfiles`, then run `./install.sh` (idempotent, safe to re-run).
To manage a new tool: drop its folder into `.config/` and re-run.

Not tracked, deliberately:

- Ollama models in `~/.ollama` (3.7 GB, plus its private key) — only the
  `Modelfile` under `.config/ollama/models/` is managed
- OpenCode secrets/session in `.config/opencode/` (`service.json`, `cli.json`,
  gitignored) and auth state in `~/.local/share/opencode`
- App state/cache in `~/.local/share` and `~/.local/state` (yazi, zsh history…)
- Starship lives in a folder via `STARSHIP_CONFIG` (see `.zshrc`), since it
  has no native folder convention


Descriptions regarding specific attributes are attached below for: 

 System Info
 Sketchybar Items & Functions
 Aerospace (to be added)
 qutebrowser (to be added)
 jankyborders (to be added)
 fastfetch (to be added)
 karabiner (to be added)
 neovim (to be added)
 tmux (to be added)


## System Info

```
                        ..'              PC: MacBook Air (13-inch, M4, 2025)
                    ,xNMM.				 │ ├ CPU: Apple M4 (10) @ 4.46 GHz
                  .OMMMMo                │ ├ GPU: Apple M4 (10) @ 1.47 GHz [Integrated]
                  lMM"                   │ ├ MEM: 16.00 GiB
        .;loddo:.  .olloddol;.           └ └ DIS: 460.43 GiB - apfs [Read-only]
      cKMMMMMMMMMMNWMMMMMMMMMM0:
    .KMMMMMMMMMMMMMMMMMMMMMMMWd.
    XMMMMMMMMMMMMMMMMMMMMMMMX.		     OS: macOS Tahoe 26.0.1 arm64
   ;MMMMMMMMMMMMMMMMMMMMMMMM:            │ ├ KRN: Darwin 25.0.0
   :MMMMMMMMMMMMMMMMMMMMMMMM:            │ ├ BIO: 13822.1.2
   .MMMMMMMMMMMMMMMMMMMMMMMMX.           │ ├ PKG: 295 (brew), 24 (brew-cask)
    kMMMMMMMMMMMMMMMMMMMMMMMMWd.         └ └ SHL: zsh 5.9
    'XMMMMMMMMMMMMMMMMMMMMMMMMMMk
     'XMMMMMMMMMMMMMMMMMMMMMMMMK.
       kMMMMMMMMMMMMMMMMMMMMMMd          DE: Liquid Glass
        ;KMMMMMMMWXXWMMMMMMMk.           │ ├ DSP: 3420x2224 @ 2x in 14", 60 Hz [Built-in]
          "cooc*"    "*coo'"             │ ├ WTM: Multicolor (Dark)
                                         └ └ TRM: tmux 3.5a

```

## Sketchybar Items & Functions
### Inspired by many sketchybar configs

Apple, Menu, Menu-switcher (from default)

From below are the items and their functions in the format Item (hover, left click, right click)

**Left**

Aerospace, Front Apps, Geek toggle, cpu, mem, net, sto

**Right**

Bluetooth, Github, Weather, Reminder, Calender, Input Source , Brightness, Volume, Wifi , Battery, Clock

