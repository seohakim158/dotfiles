from qutebrowser.api import interceptor

config.load_autoconfig(False)

# ==============================
# UI / General settings
# ==============================
c.window.hide_decoration = True
c.content.pdfjs = True
c.scrolling.smooth = True
c.tabs.close_mouse_button = "right"
c.tabs.favicons.show = "always"
c.tabs.last_close = "close"
c.tabs.mousewheel_switching = False
c.tabs.new_position.unrelated = "last"
c.url.default_page = "https://www.google.com"
c.url.start_pages = ["https://www.google.com"]
c.content.tls.certificate_errors = "load-insecurely"
c.downloads.position = "bottom"
c.downloads.location.prompt = False
c.downloads.location.directory = "/Users/davidseohakim/Downloads"
c.downloads.remove_finished = -1
c.content.javascript.clipboard = "access"
c.content.register_protocol_handler = True
c.auto_save.session = True
c.history_gap_interval = -1
c.content.fullscreen.window = True
c.editor.command = [
    "/Applications/iTerm.app/Contents/MacOS/iTerm2",
    "/opt/homebrew/bin/nvim",
    "{file}",
]
c.content.headers.do_not_track = True
c.content.headers.accept_language = "en-US,en;q=0.9"
c.content.headers.referer = "same-domain"
c.content.headers.user_agent = "Mozilla/5.0 ({os_info}) AppleWebKit/{webkit_version} (KHTML, like Gecko) {upstream_browser_key}/{upstream_browser_version_short} Safari/{webkit_version}"
c.content.headers.custom = {}
c.content.canvas_reading = True

# Search engines
c.url.searchengines = {
    "DEFAULT": "https://www.google.com/search?q={}",
    "r": "https://www.reddit.com/r/{}",
    "w": "https://en.wikipedia.org/wiki/{}",
    "t": "https://translate.google.com/?sl=auto&tl=en&text={}",
    "n": "https://namu.wiki/w/{}",
    "g": "https://github.com/{}",
    "p": "https://paper.sc/search/?as=page&query={}",
    "ㄴ": "https://search.naver.com/search.naver?where=nexearch&sm=top_hty&fbm=0&ie=utf8&query={}&ackey=rimhp1yr",
}

# Completion (search suggestions popup)
c.completion.show = "always"
c.completion.height = "10%"
c.completion.shrink = True
c.completion.scrollbar.width = 5
c.completion.open_categories = ["history"]

c.fonts.hints = "10pt monospace"
c.hints.selectors["all"] = ["*"]
c.hints.selectors["src"] = ["[src]"]

c.hints.mode = "letter"
c.hints.chars = "abcdefghijklmnopqrstuvwxyz"

# ==============================
# Tab colors
# ==============================

c.statusbar.widgets = [
    "progress",
    "url",
    "history",
    "search_match",
    "scroll",
    "keypress",
    "tabs",
]

c.colors.statusbar.normal.bg = "#000000"
c.colors.statusbar.insert.bg = "#d20f39"
c.colors.statusbar.caret.bg = "#babbf1"
c.colors.statusbar.command.bg = "#ffffff"
c.colors.statusbar.command.fg = "#000000"
c.colors.statusbar.passthrough.bg = "#1e66f5"
c.colors.statusbar.private.bg = "#4c4f69"

c.input.insert_mode.auto_enter = False
c.input.insert_mode.auto_leave = False

c.tabs.title.alignment = "center"
c.tabs.title.elide = "right"
c.tabs.show = "multiple"
c.tabs.wrap = False

c.input.partial_timeout = 1000

c.tabs.title.format = "{index}. {private}{audio}{current_title}"

c.tabs.title.format_pinned = "{index}{audio}"

c.tabs.indicator.width = 0  # hides colored left indicator if you prefer a clean look

c.window.title_format = "[{id}] {perc}{current_title}"

c.colors.statusbar.url.error.fg = "#e78284"
c.colors.statusbar.url.fg = "#ef9f76"
c.colors.statusbar.url.hover.fg = "#8caaee"
c.colors.statusbar.url.success.http.fg = "#626880"
c.colors.statusbar.url.success.https.fg = "#ffffff"
c.colors.statusbar.url.warn.fg = "#e5c890"

# Pinned tabs
c.colors.tabs.pinned.selected.odd.bg = "#333333"
c.colors.tabs.pinned.selected.even.bg = "#222222"
c.colors.tabs.pinned.odd.bg = "#777777"
c.colors.tabs.pinned.even.bg = "#888888"

# Non-pinned tabs
c.colors.tabs.selected.odd.bg = "#e78284"
c.colors.tabs.selected.even.bg = "#ef9f76"
c.colors.tabs.odd.bg = "#8caaee"
c.colors.tabs.even.bg = "#babbf1"

# Optional: adjust foreground so text stays readable
c.colors.tabs.selected.odd.fg = "#000000"
c.colors.tabs.selected.even.fg = "#000000"
c.colors.tabs.odd.fg = "#000000"
c.colors.tabs.even.fg = "#000000"
c.colors.tabs.pinned.selected.odd.fg = "#ffffff"
c.colors.tabs.pinned.selected.even.fg = "#ffffff"
c.colors.tabs.pinned.odd.fg = "#ffffff"
c.colors.tabs.pinned.even.fg = "#ffffff"

# ==============================
# Hints
# ==============================

# Hint text color
c.colors.hints.fg = "#ffffff"  # white text

# Gradient background (top: white, bottom: black)
c.colors.hints.bg = (
    "qlineargradient(x1:0, y1:0, x2:0, y2:1, stop:0 #FBFBFB, stop:1 #000000)"
)

# Highlight matched characters
c.colors.hints.match.fg = "#ffffff"

c.hints.border = "1px solid #888888"  # 1px solid gray border around each hint

# ==============================
# Keybindings (lowercase)
# ==============================
# ==============================
# Korean → Latin mapping (normal mode)
# ==============================
korean_aliases = {
    "ㅂ": "q",
    "ㅈ": "w",
    "ㄷ": "e",
    "ㄱ": "r",
    "ㅅ": "t",
    "ㅛ": "y",
    "ㅕ": "u",
    "ㅑ": "i",
    "ㅐ": "o",
    "ㅔ": "p",
    "ㅁ": "a",
    "ㄴ": "s",
    "ㅇ": "d",
    "ㄹ": "f",
    "ㅎ": "g",
    "ㅗ": "h",
    "ㅓ": "j",
    "ㅏ": "k",
    "ㅣ": "l",
    "ㅋ": "z",
    "ㅌ": "x",
    "ㅊ": "c",
    "ㅍ": "v",
    "ㅠ": "b",
    "ㅜ": "n",
    "ㅡ": "m",
}


def bilingual(key, command):
    config.bind(key, command, mode="normal")
    for kr, en in korean_aliases.items():
        if en == key:
            config.bind(kr, command, mode="normal")


# ==============================
# Keybindings (lowercase)
# ==============================
bilingual("q", "tab-prev")
bilingual("w", "tab-close -f")
bilingual("e", "tab-next")
bilingual("r", "reload")
bilingual("t", "cmd-set-text -s :open -t -r")
bilingual("y", "yank")
bilingual("u", "undo")
bilingual("i", "hint inputs -f ;; cmd-later 10 mode-enter insert")
bilingual("o", "cmd-set-text -s :open ")
bilingual("p", "tab-pin")
bilingual("a", "tab-move -")
config.bind(
    "s",
    "hint src spawn --detach /opt/homebrew/bin/mpv --no-border --force-window=immediate --ontop --autofit-larger=100%x100% {hint-url}",
)
# config.bind(
#     "sq",
#     "hint url spawn --detach open -na /Applications/mpv.app --args --no-border --geometry=1400+7+7 --force-window=immediate --ontop {hint-url}",
# )
# config.bind(
#     "se",
#     "hint url spawn --detach open -na /Applications/mpv.app --args --no-border --geometry=1400-7+7 --force-window=immediate --ontop {hint-url}",
# )
# config.bind(
#     "sz",
#     "hint url spawn --detach open -na /Applications/mpv.app --args --no-border --geometry=1400+7-7 --force-window=immediate --ontop {hint-url}",
# )
# config.bind(
#     "sc",
#     "hint url spawn --detach open -na /Applications/mpv.app --args --no-border --geometry=1400-7-7 --force-window=immediate --ontop {hint-url}",
# )
bilingual("d", "tab-move +")
bilingual("f", "hint all")
bilingual("g", "tab-give")
bilingual("h", "scroll left")
bilingual("j", "scroll down")
bilingual("k", "scroll up")
bilingual("l", "scroll right")
config.bind(";", "cmd-set-text -s :quickmark-load -t")
config.bind("'", "cmd-repeat-last")
config.bind('"', "cmd-set-text -s :help -t")
bilingual("z", "back -q")
bilingual("x", "forward -q")
bilingual("c", "cmd-set-text -s :session-load")
bilingual("v", "cmd-set-text -s :session-save")
bilingual(
    "b",
    "config-cycle statusbar.show in-mode always ;; config-cycle tabs.show switching multiple",
)
bilingual("n", "jump-mark scroll")
bilingual("m", "tab-mute")
config.bind(",", "search-prev")
config.bind(".", "search-next")
config.bind("/", "cmd-set-text /")
config.bind("`", "config-source ;; message-info 'Config reloaded.'")
config.bind("~", "greasemonkey-reload")
config.bind("-", "zoom-out -q")
config.bind("=", "zoom-in -q")
config.bind("0", "zoom 100 -q")
config.bind("<Escape>", "clear-messages")
config.bind("<Tab>[", "navigate decrement")
config.bind("<Tab>]", "navigate increment")
config.bind("{", "navigate prev")
config.bind("}", "navigate next")
config.bind("<Return>", "fake-key <Return>")

for i in range(1, 9):
    config.bind(f"<Tab>{i}", f"tab-focus {i}")
config.bind("<Tab>0", "tab-focus 10")
config.bind("<Tab>-", "tab-focus -1")
extra_keys = ["!", "@", "#", "$", "%", "^", "&", "*", "(", ")"]
for idx, key in enumerate(extra_keys):
    config.bind(f"<Tab>{key}", f"tab-focus {11 + idx}")

# ==============================
# Keybindings (uppercase)
# ==============================
config.bind("Qx", "quit")
config.bind("Qc", "close")
config.bind("Qs", "quit --save")
config.bind("Wt", "tab-only -P keep")
config.bind("Ww", "window-only")
config.bind("E", "macro-run")
config.bind("R", "macro-record")
config.unbind("T")
config.bind("Tw", "cmd-set-text -s :open -w")
config.bind("Tn", "tab-clone")
config.bind("Tp", "cmd-set-text -s :open -p")
config.bind("TP", "yank ;; cmd-later 1 :open -p -- {clipboard}")
config.bind("Tb", "cmd-set-text -s :open -b")
config.bind("Tc", "yank selection ;; cmd-later 1 :open -t -r -- {clipboard}")
config.bind("Ts", "cmd-set-text -s :tab-select")
config.bind("Tl", "cmd-set-text -s :open -t")
# config.bind("Yd", "yank domain")
# config.bind("Ys", "yank selection")
# config.bind("Yt", "yank title")
config.bind("Y", "history -t")
config.bind("U", "undo -w")
config.bind("I", "scroll-to-perc 0")
config.bind("O", "cmd-set-text :open {url:pretty}")
config.bind("P", "print")
config.bind(
    "S",
    "config-cycle content.user_stylesheets ['stylesheets/dark.css'] ['stylesheets/light.css']",
)
config.set("content.user_stylesheets", [])
config.unbind("D")
config.bind("Dd", "download")
config.bind("Do", "download-open")
config.bind("Dc", "download-clear")
config.bind("Dx", "download-cancel")
config.bind("Dr", "download-retry")
config.bind("F", "hint all -r")
config.bind("G", "cmd-set-text -s :tab-give")
config.bind("H", "scroll-px -10 0")
config.bind("J", "scroll-px 0 10")
config.bind("K", "scroll-px 0 -10")
config.bind("L", "scroll-px 10 0")
config.bind("Z", "back -t")
config.bind("X", "forward -t")
# config.bind("C", "config-cycle -p -u {url} content.cookies.accept never all ;; reload")
config.bind("C", "open -t -r qute://history")
config.bind("V", "cmd-set-text -s :session-delete")
config.bind("N", "set-mark scroll")
config.bind("M", "scroll-to-perc")

config.bind("<Escape>", "mode-leave", mode="command")
config.bind("<Escape>", "mode-leave", mode="passthrough")
config.unbind("<Shift-Escape>", mode="passthrough")


config.bind("[", "mode-enter normal", mode="insert")
config.bind("[", "mode-enter normal", mode="passthrough")
config.bind("]", "mode-enter insert", mode="normal")
config.bind("]", "mode-enter insert", mode="passthrough")
config.bind("\\", "mode-enter passthrough", mode="normal")
config.bind("\\", "mode-enter passthrough", mode="insert")
config.bind("<Meta-[>", "fake-key [", mode="insert")
config.bind("<Meta-[>", "fake-key [", mode="passthrough")
config.bind("<Meta-\\>", "fake-key \\", mode="insert")
config.bind("<Meta-]>", "fake-key ]", mode="passthrough")

config.source("adblock.py")
