# dotfiles
macOS + Linux system dotfiles

This is the private repo to store my macOS system dotfiles. The same repo
(and `install.sh`) also works on Linux.

## Install / layout

The repo mirrors `$HOME`, so it doubles as the map of what is managed:

- `.config/<tool>` → `~/.config/<tool>` (aerospace, borders, btop, cava, fastfetch,
  ghostty, karabiner, linearmouse, look, mpd, ncmpcpp, nvim, ollama, opencode, pi,
  rift, riftborders, sketchybar, spicetify, starship, tmux, yazi, zed, …)
  — most tools natively use `$XDG_CONFIG_HOME`
- `.zshrc`, `.zprofile`, `.gitconfig`, `.npmrc`, `.qutebrowser` → `$HOME`
  (plus `.look` → `.config/look` compat symlink: Look.app reads ~/.look/config)

Clone to `~/.dotfiles`, then run `./install.sh` (idempotent, safe to re-run).
Pi itself is installed via `npm install -g @earendil-works/pi-coding-agent`; its agent dir is pointed at `.config/pi/agent` via `PI_CODING_AGENT_DIR` in `.zprofile`.
To manage a new tool: drop its folder into `.config/` and re-run. If a tool's
folder is mostly runtime state (sessions, sqlite, logs), put just its config
files under a matching folder in the repo root and add them to the file list
in `install.sh` instead.

Not tracked, deliberately:

- Ollama models in `~/.ollama` (3.7 GB, plus its private key) — only the
  `Modelfile` under `.config/ollama/models/` is managed
- OpenCode secrets/session in `.config/opencode/` (`service.json`, `cli.json`,
  gitignored) and auth state in `~/.local/share/opencode`
- App state/cache in `~/.local/share` and `~/.local/state` (yazi, zsh history…)
- Starship lives in a folder via `STARSHIP_CONFIG` (see `.zshrc`), since it
  has no native folder convention

## iTerm2 (macOS)

- `.config/iterm2/DynamicProfiles/ghostty.json` is an iTerm2 dynamic profile
  mirroring the Ghostty config: SpaceMono Nerd Font 12, the same 16-color
  palette, cursor/selection colors, block cursor without blink, 50%
  transparency + blur, 1000-line scrollback, Option key as normal.
  `install.sh` links it into
  `~/Library/Application Support/iTerm2/DynamicProfiles/`.
- `.config/iterm2/apply-defaults.sh` makes that profile the default and
  enables quit-when-all-windows-close. Quit iTerm2 before running it
  (iTerm2 rewrites its preferences on exit).
- The `.itermcolors` files are there for manual import.
- Not settable from a profile file (do it once in the GUI): the window/tab
  theme and key bindings. For Ghostty's Cmd+[ / Cmd+] tab switching, bind
  them in Settings > Keys (iTerm2 uses those for pane navigation by default).

## Linux

Same repo, same script:

```sh
git clone --recurse-submodules git@github.com:seohakim158/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh
```

`install.sh` detects the OS. On Linux it skips the macOS-only configs
(aerospace, borders, karabiner, linearmouse, rift, riftborders, sketchybar,
spicetify, `wm-swap.sh`, `~/.look`) and links everything else (zsh, tmux,
starship, ghostty, nvim, yazi, opencode, …). A plain `git clone` without
`--recurse-submodules` also works: `install.sh` initializes the submodules.

Things the shell config uses if present (each is guarded, nothing breaks
without them): tmux, fzf, zoxide, starship, eza, btop, yazi, neovim.
`zsh-syntax-highlighting` and `zsh-history-substring-search` are found in
either Homebrew or the distro package locations. On a desktop: iTerm2
(macOS) or Ghostty (Linux), plus the SpaceMono Nerd Font.

Homebrew on Linux is optional: if present in `/home/linuxbrew/.linuxbrew`,
`.zprofile` picks it up; distro packages work too.

- opencode: install it, then `opencode auth login` on the Linux side
  (secrets are gitignored, not part of this repo).
- mpd: `.config/mpd/mpd.conf` ships the macOS CoreAudio output; on Linux
  comment it out and uncomment the pulse/alsa output.
- ncmpcpp connects over TCP (`127.0.0.1`) so it works on both OSes.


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

