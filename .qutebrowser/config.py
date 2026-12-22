import os
import shutil
import sys

from qutebrowser.api import interceptor

config.load_autoconfig(False)

# ==============================
# UI / General settings
# ==============================
# Square corners in the browser UI (hints, keyhint popup, prompts).
# Web content is squared separately by stylesheets/no-radius.css.
c.hints.radius = 0
c.keyhint.radius = 0
c.prompt.radius = 0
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
c.downloads.location.directory = os.path.expanduser("~/Downloads")
c.downloads.remove_finished = -1
c.content.javascript.clipboard = "access"
c.content.register_protocol_handler = True
c.auto_save.session = True
c.history_gap_interval = -1
c.content.fullscreen.window = True
_nvim = shutil.which("nvim") or "/usr/bin/nvim"
if sys.platform == "darwin":
    # iTerm2 has no `-e` flag; ask it via AppleScript to run the editor.
    _editor = "tell application \"iTerm2\" to create window with default profile command \"%s '{file}'\"" % _nvim
    c.editor.command = ["/usr/bin/osascript", "-e", _editor]
else:
    # Linux/other: open the editor in the configured or first available terminal.
    _term = os.environ.get("TERMINAL") or next(
        (t for t in ("x-terminal-emulator", "kitty", "alacritty", "gnome-terminal", "konsole")
         if shutil.which(t)), None)
    c.editor.command = [_term, "-e", _nvim, "{file}"] if _term else [_nvim, "{file}"]
c.content.headers.do_not_track = True
c.content.headers.accept_language = "en-US,en;q=0.9"
c.content.headers.referer = "same-domain"
c.content.headers.user_agent = "Mozilla/5.0 ({os_info}) AppleWebKit/{webkit_version} (KHTML, like Gecko) {upstream_browser_key}/{upstream_browser_version_short} Safari/{webkit_version}"
c.content.headers.custom = {}
c.content.canvas_reading = True
# Google Sheets tab crashes on click (Qt 6.11): accelerated 2D canvas is
# the known Sheets/PDF.js glitch+crash path in QtWebEngine, and the
# autofilled Hangouts extension segfaults on Google pages in 6.11
# (qutebrowser #8914; this build does not auto-disable it). Both need a
# restart to take effect -- :restart after :config-source.
c.qt.workarounds.disable_accelerated_2d_canvas = "auto"
c.qt.workarounds.disable_hangouts_extension = True
# Typing in Sheets segfaulted the main process in QObject::event (posted
# accessibility/IME events) even with the above. Renderer accessibility
# is the remaining documented Google-page segfault path (QTBUG-142320);
# "auto" only disables it on Qt 6.10.1, so force it on 6.11 too.
c.qt.workarounds.disable_accessibility = "always"
# Sheets click/type/open segfaults are AutofillPopupController::updateModel
# crashing in libqcocoa (fault-log stack 2026-12-15): Qt 6.11.0 native
# popup windows are incompatible with macOS 27.2.1 (qutebrowser #9061;
# fixed upstream in Qt 6.12, no release ships it yet). Sheets' cell editor
# triggers autofill popup updates on focus/typing, so disable Chromium's
# Autofill feature entirely via qt.args (merged into --disable-features).
c.qt.args = [
    "enable-features=AutofillDisableFilling",
    "disable-features=Autofill,AutofillServerCommunication",
]
# Undo in Google editors (verified live 2026-12-15): qutebrowser's
# googledocs JS quirk spoofs navigator.userAgent in the page world to
# Linux/Firefox 88, which puts Docs into non-Mac mode (Ctrl+Z only)
# while Sheets still expects Cmd+Z -- no single remap satisfies both.
# Skipping the quirk makes Docs see the real Mac UA and accept Cmd+Z
# like Sheets. Tradeoff: the quirk exists for QTBUG-69652 (dead keys
# in Docs); re-enable it (remove this line) if accented/dead-key
# typing in Docs regresses. Takes effect on next Docs/Sheets load.
c.content.site_specific_quirks.skip = ["ua-googledocs"]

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

# Map every generic web font family to SpaceMono Nerd Font Mono. This applies at first
# paint and also covers generic fonts used in canvas / shadow DOM, which the
# greasemonkey injector cannot reach. Sites naming a concrete/web font are
# handled by greasemonkey/monospace-injector.js instead.
for _family in ["standard", "serif", "sans_serif", "fixed", "cursive", "fantasy"]:
    setattr(c.fonts.web.family, _family, "SpaceMono Nerd Font Mono")
# No per-site exemptions elsewhere (including Google Docs), except slides:
# inside Google Slides / slides.com decks the author-chosen fonts must
# survive, and the generic mapping above would override generic families
# there even though greasemonkey/monospace-injector.js no longer forces the
# slide canvas. Reset generic families to the qutebrowser default ("") on
# those URLs only; the surrounding editor/presentation chrome still gets
# SpaceMono from the injector's blanket rule.
for _pattern in (
    "*://docs.google.com/presentation/*",
    "*://slides.google.com/*",
    "*://slides.com/*",
):
    for _family in ["standard", "serif", "sans_serif", "fixed", "cursive", "fantasy"]:
        config.set(f"fonts.web.family.{_family}", "", _pattern)

# SpaceMono Nerd Font Mono runs large/wide for its nominal size (advance is
# ~0.67em vs JetBrains Mono's 0.6em), so shrink the web defaults to match the
# previous visual size. Note: this only affects em/rem-sized text; sites
# specifying absolute px sizes keep them (just rendered in SpaceMono).
c.fonts.web.size.default = 14
c.fonts.web.size.default_fixed = 11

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
c.colors.statusbar.normal.fg = "#ffffff"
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
c.colors.hints.fg = "#000000"  # black text

# Gradient background (top: near-white, bottom: white)
c.colors.hints.bg = (
    "qlineargradient(x1:0, y1:0, x2:0, y2:1, stop:0 #FBFBFB, stop:1 #ffffff)"
)

# Highlight matched characters
c.colors.hints.match.fg = "#000000"

c.hints.border = "1px solid #888888"  # 1px solid gray border around each hint

# ==============================
# Keybindings (lowercase)
# ==============================

# Korean IME keystrokes (normal mode): notify instead of acting on them
for kr_key in "ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔㅁㄴㅇㄹㅎㅗㅓㅏㅣㅋㅌㅊㅍㅠㅜㅡ":
    config.bind(kr_key, "message-info 'Korean detected'")
config.bind("q", "tab-prev")
config.bind("w", "spawn --userscript tab-protection close")
config.bind("e", "tab-next")
config.bind("r", "reload")
config.bind("t", "cmd-set-text -s :open -t -r")
config.bind("y", "yank")
config.bind("u", "undo")
config.bind("i", "hint inputs -f ;; cmd-later 10 mode-enter insert")
config.bind("o", "cmd-set-text -s :open ")
config.bind("p", "tab-pin")
config.bind("a", "tab-move -")
_mpv = shutil.which("mpv") or "/usr/bin/mpv"
config.bind(
    "s",
    f"hint src spawn --detach {_mpv} --no-border --force-window=immediate --ontop --autofit-larger=100%x100% {{hint-url}}",
)
config.bind("d", "tab-move +")
config.bind("f", "hint all")
config.bind("g", "tab-give")
config.bind("h", "scroll left")
config.bind("j", "scroll down")
config.bind("k", "scroll up")
config.bind("l", "scroll right")
config.bind(";", "cmd-set-text -s :quickmark-load -t")
config.bind("'", "cmd-repeat-last")
config.bind('"', "cmd-set-text -s :help -t")
config.bind("z", "back -q")
config.bind("x", "forward -q")
config.bind("c", "cmd-set-text -s :session-load")
config.bind("v", "cmd-set-text -s :session-save")
config.bind(
    "b",
    "config-cycle statusbar.show in-mode always ;; config-cycle tabs.show switching multiple",
)
config.bind("n", "jump-mark scroll")
config.bind("m", "tab-mute")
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
config.bind("I", "spawn --userscript tab-protection toggle")
config.bind("O", "cmd-set-text :open {url:pretty}")
config.bind("P", "print")
# S toggles a true inverse of every webpage colour (stylesheets/inverse.css:
# filter: invert(1) on <html>). Only content.user_stylesheets is touched, so
# the top/bottom bars (tabs/statusbar colours) and the preferred colour
# scheme are never changed by S. Single-setting cycle (startup value below
# is the second cycle value), so it cannot desync. No spaces inside [...]
# lists: qutebrowser's command splitter would break the values apart.
config.bind(
    "S",
    "config-cycle content.user_stylesheets "
    "['stylesheets/inverse.css','stylesheets/no-radius.css'] "
    "['stylesheets/no-radius.css']",
)
config.set("content.user_stylesheets", ["stylesheets/no-radius.css"])
config.unbind("D")
config.bind("Dd", "download")
config.bind("Do", "download-open")
config.bind("Dc", "download-clear")
config.bind("Dx", "download-cancel")
config.bind("Dr", "download-retry")
config.bind("F", "hint all -r")
config.bind("G", "cmd-set-text -s :tab-give")
config.bind("H", "scroll-px -10 0")
# config.bind("J", "scroll-px 0 10")
# config.bind("K", "scroll-px 0 -10")
config.bind("J", "scroll-to-perc 100")
config.bind("K", "scroll-to-perc 0")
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

config.bind("\\", "mode-enter passthrough", mode="normal")

# Undo/redo in Google editors: with the ua-googledocs quirk skipped
# (above), Docs sees the Mac UA and -- like Sheets -- accepts Cmd+Z.
# Karabiner remaps both Cmd+Z and Ctrl+Z (and Shift/redo variants) to
# a single Cmd+Z / Cmd+Shift+Z for qutebrowser (bundle ids
# org.qutebrowser.qutebrowser(612) / org.python.python), so either
# physical chord undoes in Docs, Sheets (insert and passthrough),
# and plain editable pages. Do not remap to Ctrl unless the quirk
# is re-enabled: with the quirk, Docs is Linux-mode (Ctrl only)
# while Sheets still wants Cmd, and no single remap satisfies both.
# (No Z bindings here: fake-key events lack native scan codes which
# Google editors' undo shortcut matcher rejects. Direct events work.)

config.source("adblock.py")
