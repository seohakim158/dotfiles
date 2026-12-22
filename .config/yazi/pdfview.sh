#!/usr/bin/env bash
# pdfview - terminal PDF viewer (poppler + ImageMagick)
#
# Rendering:
#   kitty    strips are transmitted once as PNG virtual placements and
#            drawn with Unicode placeholder cells. Tmux stores those
#            cells, so the page stays visible in an unfocused pane and
#            scrolling only rewrites cells. Auto-selected for Ghostty
#            (supports kitty Unicode placeholders).
#            Force with PDFVIEW_GRAPHICS=kitty.
#   symbols  chafa character-cell fallback for other terminals.
#            Force with PDFVIEW_GRAPHICS=symbols.
# Strips are built lazily: the strip on screen is built synchronously,
# the rest in the background (kitty mode), and queued keys are
# coalesced into a single redraw, so zoom/pan/scroll stay cheap.
#
# Keys:  j / space / down / wheel-down   scroll down (next page at bottom)
#        k / up / wheel-up               scroll up (prev page at top)
#        h / l / left / right            pan left / right (when zoomed in)
#        + / =                           zoom in
#        - / _                           zoom out
#        0                               reset zoom (fit width) and position
#        m / M                           fit page height / fit page width
#        g                               go to page      G   last page
#        1-9                             jump to page
#        r                               reload PDF from disk
#        q                               quit
#
# Live mode (for latexmk/VimTeX): the file is polled (~0.3s); when it
# changes and settles, the page is re-rendered in place preserving
# position. If "<file>.page" exists (nvim autocmd writes the cursor's
# page there on save), the viewer follows it to that page.

DPI=${PDFVIEW_DPI:-300}
SCROLL_ROWS=15
MAX_STRIP_W=${PDFVIEW_MAX_WIDTH:-0}   # cap strip pixel width (0 = full width)
KITTY_MAX_W=${PDFVIEW_KITTY_MAX_WIDTH:-1600}  # cap kitty source width: full-width
                                # sources are slow to decode and paint
ZOOM_LEVELS=(50 75 100 150 200 300 400 600)

# ---------- setup ----------------------------------------------------------

file=$1
if [[ -z $file || ! -f $file ]]; then
    printf 'Usage: %s file.pdf\n' "${0##*/}" >&2
    exit 1
fi

LOGF="${PDFVIEW_LOG:-$HOME/.local/state/yazi/pdfview.log}"
log_msg() {
    mkdir -p "$(dirname "$LOGF")" 2>/dev/null
    printf '%s %s\n' "$(date '+%H:%M:%S')" "$*" >>"$LOGF" 2>/dev/null || true
}
log_msg "early-start file=$file TMUX=${TMUX:+set} TERM_PROGRAM=${TERM_PROGRAM:-} PATH=$PATH"

# Graphics mode: kitty placeholders or chafa symbols.
graphics=symbols
case ${PDFVIEW_GRAPHICS:-auto} in
    kitty) graphics=kitty ;;
    symbols) graphics=symbols ;;
    auto)
        # Only Ghostty supports kitty Unicode placeholders; iTerm2 does not,
        # so it stays on the chafa fallback.
        if [[ $TERM_PROGRAM == ghostty ]]; then
            graphics=kitty
        fi
        ;;
esac

for cmd in pdfinfo pdftoppm magick stty; do
    command -v "$cmd" >/dev/null || { printf 'Missing dependency: %s\n' "$cmd" >&2; exit 1; }
done
if [[ $graphics == symbols ]]; then
    command -v chafa >/dev/null || { printf 'Missing dependency: chafa\n' >&2; exit 1; }
else
    command -v base64 >/dev/null || { printf 'Missing dependency: base64\n' >&2; exit 1; }
fi

n_pages=$(pdfinfo "$file" 2>/dev/null | awk '/^Pages:/ {print $2}')
if [[ ! $n_pages =~ ^[0-9]+$ ]] || ((n_pages < 1)); then
    printf 'Could not read PDF page count\n' >&2
    exit 1
fi

tmp=$(mktemp -d)

LOGF="${PDFVIEW_LOG:-$HOME/.local/state/yazi/pdfview.log}"
mkdir -p "$(dirname "$LOGF")" 2>/dev/null
log_msg() {
    printf '%s %s\n' "$(date '+%H:%M:%S')" "$*" >>"$LOGF" 2>/dev/null || true
}
log_msg "start graphics=$graphics file=$file TMUX=${TMUX:+set} TERM_PROGRAM=${TERM_PROGRAM:-}"

cleanup() {
    log_msg "exit rc=$? graphics=$graphics cols=$cols rows=$rows cell=${cell_w}x${cell_h} term=${term_w_px}x${term_h_px} ioctl=${IOCTL_W}x${IOCTL_H} zoom=$zoom page=$page"
    [[ -n $bpid ]] && kill "$bpid" 2>/dev/null
    if [[ $graphics == kitty ]]; then
        local _id
        for _id in "${gen_image_ids[@]}"; do delete_kitty_image "$_id"; done
    fi
    rm -rf "$tmp"
    stty echo 2>/dev/null
    printf '\033[?1006l\033[?1000l'
    if [[ $graphics == kitty ]]; then
        printf '\033[2J\033[H'   # no alt screen to leave: clear the frame we drew
    else
        tput rmcup
    fi
    tput cnorm
}
trap cleanup EXIT
trap 'exit 130' INT TERM
trap 'resized=1' WINCH
trap '' TTOU TTIN   # never stop on tty I/O from a background pgrp (Yazi opener)

# ---------- state ----------------------------------------------------------

page=0              # zero-based page index
zoom=100            # percent, relative to fit-width
scroll_i=0          # vertical scroll step within the page
col_i=0             # horizontal pan step (quarter-viewport steps)
resized=0
need_clear=1        # full-screen clear only when size/position layout changes
dims=()             # cached "w h" (master raster px) per page
page_gray=()        # per page: 1 if page has no color (gray strips encode faster/smaller)
stamp=""            # mtime-size stamp of the loaded PDF (live-reload watch)
pending_stamp=""    # candidate new stamp, awaiting stability across polls
pending_count=0     # consecutive polls pending_stamp has been seen unchanged
last_sidecar=""     # last "<file>.page" value followed (live sync)
built_key=""        # page|zoom|x_off|cols|rows|graphics the strips were cut for
strip_dir=""        # directory holding the current generation's strips
bpid=""             # pid of the background strip builder, if any
GEN_KEY="" GEN_DIR="" SH_PX=0
next_image_id=1
gen_image_ids=()    # kitty image ids transmitted for the current generation
# Kitty row/column diacritics (first 128; index = row or column). UTF-8 bytes.
DIACRITICS=(
    $'\xcc\x85' $'\xcc\x8d' $'\xcc\x8e' $'\xcc\x90' $'\xcc\x92' $'\xcc\xbd' $'\xcc\xbe' $'\xcc\xbf'
    $'\xcd\x86' $'\xcd\x8a' $'\xcd\x8b' $'\xcd\x8c' $'\xcd\x90' $'\xcd\x91' $'\xcd\x92' $'\xcd\x97'
    $'\xcd\x9b' $'\xcd\xa3' $'\xcd\xa4' $'\xcd\xa5' $'\xcd\xa6' $'\xcd\xa7' $'\xcd\xa8' $'\xcd\xa9'
    $'\xcd\xaa' $'\xcd\xab' $'\xcd\xac' $'\xcd\xad' $'\xcd\xae' $'\xcd\xaf' $'\xd2\x83' $'\xd2\x84'
    $'\xd2\x85' $'\xd2\x86' $'\xd2\x87' $'\xd6\x92' $'\xd6\x93' $'\xd6\x94' $'\xd6\x95' $'\xd6\x97'
    $'\xd6\x98' $'\xd6\x99' $'\xd6\x9c' $'\xd6\x9d' $'\xd6\x9e' $'\xd6\x9f' $'\xd6\xa0' $'\xd6\xa1'
    $'\xd6\xa8' $'\xd6\xa9' $'\xd6\xab' $'\xd6\xac' $'\xd6\xaf' $'\xd7\x84' $'\xd8\x90' $'\xd8\x91'
    $'\xd8\x92' $'\xd8\x93' $'\xd8\x94' $'\xd8\x95' $'\xd8\x96' $'\xd8\x97' $'\xd9\x97' $'\xd9\x98'
    $'\xd9\x99' $'\xd9\x9a' $'\xd9\x9b' $'\xd9\x9d' $'\xd9\x9e' $'\xdb\x96' $'\xdb\x97' $'\xdb\x98'
    $'\xdb\x99' $'\xdb\x9a' $'\xdb\x9b' $'\xdb\x9c' $'\xdb\x9f' $'\xdb\xa0' $'\xdb\xa1' $'\xdb\xa2'
    $'\xdb\xa4' $'\xdb\xa7' $'\xdb\xa8' $'\xdb\xab' $'\xdb\xac' $'\xdc\xb0' $'\xdc\xb2' $'\xdc\xb3'
    $'\xdc\xb5' $'\xdc\xb6' $'\xdc\xba' $'\xdc\xbd' $'\xdc\xbf' $'\xdd\x80' $'\xdd\x81' $'\xdd\x83'
    $'\xdd\x85' $'\xdd\x87' $'\xdd\x89' $'\xdd\x8a' $'\xdf\xab' $'\xdf\xac' $'\xdf\xad' $'\xdf\xae'
    $'\xdf\xaf' $'\xdf\xb0' $'\xdf\xb1' $'\xdf\xb3' $'\xe0\xa0\x96' $'\xe0\xa0\x97' $'\xe0\xa0\x98' $'\xe0\xa0\x99'
    $'\xe0\xa0\x9b' $'\xe0\xa0\x9c' $'\xe0\xa0\x9d' $'\xe0\xa0\x9e' $'\xe0\xa0\x9f' $'\xe0\xa0\xa0' $'\xe0\xa0\xa1' $'\xe0\xa0\xa2'
    $'\xe0\xa0\xa3' $'\xe0\xa0\xa5' $'\xe0\xa0\xa6' $'\xe0\xa0\xa7' $'\xe0\xa0\xa9' $'\xe0\xa0\xaa' $'\xe0\xa0\xab' $'\xe0\xa0\xac'
)
PH=$'\xf4\x8e\xbb\xae'   # U+10EEEE placeholder character

master_w=0 master_h=0                       # master raster size (DPI px)
cols=0 rows=0                               # drawable terminal area (last line = status)
term_w_px=0 term_h_px=0                     # drawable area in terminal pixels
crop_w=0 view_h=0                           # viewport crop size in master px
pan_step=1 max_col_i=0 x_off=0              # horizontal pan geometry
step=1 max_scroll=0 max_i=0                 # vertical scroll geometry
strip_w_px=0                                # displayed strip width in px
cell_w=8 cell_h=17                          # terminal cell size px (detected, see below)
IOCTL_W=0 IOCTL_H=0                         # pixel size from TIOCGWINSZ, if available

# ---------- terminal geometry ---------------------------------------------

# Real cell size matters in pixel mode: strip widths are computed from
# it, and a wrong value leaves side margins (or a tiny image). Detection
# order: tty ioctl pixel size (what tmux reports reliably), then
# CSI 16 t, then an 8x17 guess.
detect_cell_size() {
    local reply re=$'\\[6;([0-9]+);([0-9]+)' wait=1
    printf '\033[16t' >/dev/tty
    IFS= read -rs -t "$wait" -d t reply </dev/tty || return 0
    if [[ $reply =~ $re ]]; then
        cell_h=${BASH_REMATCH[1]}
        cell_w=${BASH_REMATCH[2]}
    fi
    return 0
}

# Only called at startup and on resize, not on every redraw.
refresh_term_size() {
    local lines
    read -r lines cols < <(stty size </dev/tty)
    rows=$((lines - 1))
}

clamp_offsets() {
    ((col_i < 0)) && col_i=0
    ((col_i > max_col_i)) && col_i=$max_col_i
    x_off=$((col_i * pan_step))
    if ((master_w > crop_w)); then
        ((x_off > master_w - crop_w)) && x_off=$((master_w - crop_w))
    else
        x_off=0
    fi
    ((scroll_i < 0)) && scroll_i=0
    ((scroll_i > max_i)) && scroll_i=$max_i
}

# Page-dependent geometry for the current zoom. Integer math only, so
# no processes are spawned.
detect_pixel_size() {
    # TIOCGWINSZ pixel fields via python3 (bash cannot ioctl). Sets
    # IOCTL_W/IOCTL_H and derives cell_w/cell_h. Returns 1 if unavailable.
    IOCTL_W=0 IOCTL_H=0
    command -v python3 >/dev/null 2>&1 || return 1
    local out
    out=$(python3 -c '
import os, fcntl, struct, sys, termios
try:
    try:
        fd = os.open("/dev/tty", os.O_RDWR)
    except OSError:
        fd = 0; os.fstat(0)
    data = fcntl.ioctl(fd, termios.TIOCGWINSZ, b"\0" * 8)
    rows, cols, xpix, ypix = struct.unpack("HHHH", data)
    if xpix >= cols > 0 and ypix >= rows > 0:
        print(xpix, ypix)
    else:
        sys.exit(1)
except Exception:
    sys.exit(1)
' 2>/dev/null) || return 1
    read -r IOCTL_W IOCTL_H <<<"$out"
    [[ $IOCTL_W =~ ^[0-9]+$ && $IOCTL_H =~ ^[0-9]+$ ]] || { IOCTL_W=0; IOCTL_H=0; return 1; }
    ((cols > 0)) && cell_w=$((IOCTL_W / cols))
    ((rows > 0)) && cell_h=$((IOCTL_H / rows))
    ((cell_w < 1)) && cell_w=1
    ((cell_h < 1)) && cell_h=1
    return 0
}

update_geometry() {
    if ((IOCTL_W > 0)); then
        term_w_px=$IOCTL_W
        term_h_px=$IOCTL_H
    else
        term_w_px=$((cols * cell_w))
        term_h_px=$((rows * cell_h))
    fi
    ((term_w_px < 1)) && term_w_px=80
    ((term_h_px < 1)) && term_h_px=24
    # Viewport crop in master px: full page width at zoom <= 100,
    # a (100/zoom) slice of it above that.
    crop_w=$((master_w * 100 / zoom))
    ((crop_w > master_w)) && crop_w=$master_w
    ((crop_w < 1)) && crop_w=1
    # Crop height: the terminal's pixel height expressed in master px
    # (term_h_px / scale, scale = term_w_px*zoom/(master_w*100)). Using
    # crop_w's aspect instead would understate it at zoom < 100, where
    # crop_w is capped at the full page width (fit-height lives there).
    view_h=$((term_h_px * master_w * 100 / (term_w_px * zoom)))
    ((view_h > master_h)) && view_h=$master_h
    ((view_h < 1)) && view_h=1
    pan_step=$((crop_w / 4))
    ((pan_step < 1)) && pan_step=1
    if ((master_w > crop_w)); then
        max_col_i=$(((master_w - crop_w + pan_step - 1) / pan_step))
    else
        max_col_i=0
    fi
    # One scroll step = SCROLL_ROWS terminal rows' worth of page pixels.
    step=$((SCROLL_ROWS * cell_h * master_w * 100 / (term_w_px * zoom)))
    ((step < 1)) && step=1
    max_scroll=$((master_h > view_h ? master_h - view_h : 0))
    max_i=$(((max_scroll + step - 1) / step))
    strip_w_px=$((crop_w * term_w_px * zoom / (master_w * 100)))
    ((strip_w_px < 1)) && strip_w_px=1
    ((strip_w_px > term_w_px)) && strip_w_px=$term_w_px
    if ((MAX_STRIP_W > 0 && strip_w_px > MAX_STRIP_W)); then strip_w_px=$MAX_STRIP_W; fi
    clamp_offsets
}

cur_top() {
    local y=$((scroll_i * step))
    ((y > max_scroll)) && y=$max_scroll
    CUR_TOP=$y
}

# Preserve the viewed centre across zoom/resize changes.
frac_x=0 frac_y=0
capture_fraction() {
    cur_top
    frac_x=$(((x_off + crop_w / 2) * 10000 / master_w))
    frac_y=$(((CUR_TOP + view_h / 2) * 10000 / master_h))
}

restore_fraction() {
    local cx=$((frac_x * master_w / 10000)) cy=$((frac_y * master_h / 10000))
    local want_x=$((cx - crop_w / 2)) want_y=$((cy - view_h / 2))
    ((want_x < 0)) && want_x=0
    if ((master_w > crop_w)); then
        ((want_x > master_w - crop_w)) && want_x=$((master_w - crop_w))
    else
        want_x=0
    fi
    col_i=$(((want_x + pan_step / 2) / pan_step))
    ((want_y < 0)) && want_y=0
    ((want_y > max_scroll)) && want_y=$max_scroll
    scroll_i=$(((want_y + step / 2) / step))
    clamp_offsets
}

# ---------- zoom / fit -----------------------------------------------------

set_zoom() {
    local new=$1
    ((new < 10)) && new=10
    ((new > 800)) && new=800
    ((new == zoom)) && return 1
    capture_fraction
    zoom=$new
    update_geometry
    restore_fraction
    need_clear=1
    return 0
}

zoom_step_in() {
    local lvl
    for lvl in "${ZOOM_LEVELS[@]}"; do
        if ((lvl > zoom)); then
            set_zoom "$lvl"
            return
        fi
    done
    set_zoom $((zoom * 3 / 2 + 1))
}

zoom_step_out() {
    local lvl prev=""
    for lvl in "${ZOOM_LEVELS[@]}"; do
        ((lvl < zoom)) && prev=$lvl
    done
    if [[ -n $prev ]]; then
        set_zoom "$prev"
    else
        set_zoom $((zoom * 2 / 3))
    fi
}

fit_width() {
    ((zoom == 100 && col_i == 0)) && return 1
    capture_fraction
    zoom=100
    update_geometry
    restore_fraction
    col_i=0
    clamp_offsets
    need_clear=1
    return 0
}

fit_height() {
    local z=$((term_h_px * master_w * 100 / (master_h * term_w_px)))
    ((z < 10)) && z=10
    ((z > 800)) && z=800
    zoom=$z
    update_geometry
    scroll_i=0
    col_i=$((max_col_i / 2))
    clamp_offsets
    need_clear=1
    return 0
}

reset_view() {
    ((zoom == 100 && col_i == 0 && scroll_i == 0)) && return 1
    zoom=100
    col_i=0
    scroll_i=0
    update_geometry
    need_clear=1
    return 0
}

# ---------- pages ----------------------------------------------------------

# load_page INDEX  - rasterize (once, at master DPI) and read its size.
# The PNG is converted to PPM once: rebuilds then avoid re-inflating a
# multi-megapixel PNG on every zoom/pan change.
load_page() {
    page=$1
    stop_background
    png="$tmp/page-$((page + 1)).png"
    master="$tmp/page-$((page + 1)).ppm"
    if [[ ! -f $master ]]; then
        stty -echo 2>/dev/null
        # Render straight to PPM: pdftoppm's PNG output + a magick
        # conversion costs ~0.2s more per page for no benefit here.
        pdftoppm -f "$((page + 1))" -l "$((page + 1))" -r "$DPI" \
            -singlefile "$file" "${master%.ppm}" >/dev/null 2>&1
        [[ -f ${master%.ppm}.pgm && ! -f $master ]] && mv "${master%.ppm}.pgm" "$master"
        if [[ ! -f $master ]]; then
            # Fallback: PNG render, converted (or used directly).
            if [[ ! -f $png ]]; then
                pdftoppm -f "$((page + 1))" -l "$((page + 1))" -r "$DPI" \
                    -singlefile -png "$file" "${png%.png}" >/dev/null 2>&1 || {
                    stty echo 2>/dev/null
                    printf 'pdftoppm failed on page %d\n' "$((page + 1))" >&2; return 1; }
            fi
            magick "$png" "$master" 2>/dev/null || master=$png
            [[ $master == "$png" ]] || rm -f "$png"
        fi
        stty echo 2>/dev/null
    fi
    if [[ -z ${dims[page]:-} ]]; then   # one magick call per page, ever
        master_h=
        read -r master_w master_h < <(magick identify -format '%w %h\n' "$master")   # may return 1 if no final newline
        [[ $master_w =~ ^[0-9]+$ && $master_h =~ ^[0-9]+$ ]] || {
            printf 'magick identify failed on %s\n' "$png" >&2; return 1; }
        dims[page]="$master_w $master_h"
    fi
    master_w=${dims[page]% *} master_h=${dims[page]#* }
    scroll_i=0
    col_i=0
    need_clear=1
    built_key=""
    update_geometry
    log_msg "load_page $page master=${master_w}x${master_h} term=${term_w_px}x${term_h_px} cell=${cell_w}x${cell_h} ioctl=${IOCTL_W}x${IOCTL_H}"
    return 0
}

# Strips are built lazily: the strip on screen is built synchronously,
# the rest of the page's strips are pre-built in a background subshell
# (PNG-encoded for kitty mode, transmitted on demand), so scrolling
# rarely waits for off-screen work. Symbols
# frames are chafa-encoded once per strip into s-N.txt and then catted.
# Each generation (page|zoom|x_off|size|graphics) lives in its own
# directory, so a stale background builder can never corrupt the frame
# now on screen - its writes go to a dead directory.

strip_h_px_for() {   # $1 = slice height in master px -> SH_PX
    SH_PX=$(( $1 * strip_w_px / crop_w ))
    ((SH_PX < 1)) && SH_PX=1
}

gen_dir() {
    GEN_KEY="$page|$zoom|$x_off|$cols|$rows|$graphics"
    GEN_DIR="$tmp/gen-${GEN_KEY//|/_}"
}

stop_background() {
    if [[ -n $bpid ]]; then
        kill "$bpid" 2>/dev/null
        wait "$bpid" 2>/dev/null
        bpid=""
    fi
}

emit_kitty_apc() {   # $1 = APC payload (params;data), tmux-wrapped if needed
    if [[ -n $TMUX ]]; then
        # Tmux passthrough: every ESC in the payload (including the APC
        # terminator's) is doubled, then the DCS is closed with ESC \.
        printf '\033Ptmux;\033\033_G%s\033\033\\\033\\' "$1"
    else
        printf '\033_G%s\033\\' "$1"
    fi
}

delete_kitty_image() {   # $1 = image id
    emit_kitty_apc "a=d,d=i,i=$1,q=2"
}

transmit_kitty_strip() {   # $1=index $2=cols $3=rows $4=id $5=png file
    # Stream base64 in 4096-char chunks (one-chunk lag so the last chunk
    # gets m=0). Pacing is size-adaptive: bursts up to ~180KB paint fine
    # unpaced (verified), larger strips need throttling or tmux drops
    # chunks and the frame never renders.
    local i=$1 c=$2 r=$3 id=$4 png=$5
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$png" "$id" "$c" "$r" 2>"$tmp/build.err" <<'PYEOF' || return 1
import base64, os, sys, time
png, iid, c, r = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
raw = open(png, "rb").read()
data = base64.b64encode(raw).decode()
chunks = [data[k:k + 4096] for k in range(0, len(data), 4096)] or [""]
esc = "\x1b"
out = sys.stdout
size = len(raw)
pause = 0 if size <= 180000 else (0.003 if size <= 300000 else 0.008)
def emit(params, last=False):
    seq = f"{esc}_G{params}{esc}\\"
    if os.environ.get("TMUX"):
        out.write(esc + "Ptmux;" + seq.replace(esc, esc + esc) + esc + "\\")
    else:
        out.write(seq)
    out.flush()
    if pause and not last:
        time.sleep(pause)
for n, ch in enumerate(chunks):
    last = n == len(chunks) - 1
    emit(f"a=T,i={iid},q=2,f=100,t=d,c={c},r={r},U=1,m={0 if last else 1};{ch}", last)
PYEOF
    else
        local chunk pending="" delay=0 sz
        sz=$(wc -c <"$png" 2>/dev/null | tr -d ' ')
        ((sz > 300000)) && delay=0.008
        ((sz > 180000 && sz <= 300000)) && delay=0.003
        while IFS= read -r chunk; do
            if [[ -n $pending ]]; then
                emit_kitty_apc "a=T,i=$id,q=2,f=100,t=d,c=$c,r=$r,U=1,m=1;$pending"
                ((delay)) && sleep "$delay"
            fi
            pending=$chunk
        done < <(base64 -b 4096 < "$png" 2>>"$tmp/build.err")
        [[ -n $pending ]] || return 1
        emit_kitty_apc "a=T,i=$id,q=2,f=100,t=d,c=$c,r=$r,U=1,m=0;$pending"
    fi
    gen_image_ids+=("$id")
    printf '%s %s %s\n' "$id" "$c" "$r" >"$GEN_DIR/s-$i.meta"
    : >"$GEN_DIR/s-$i.sent"
    log_msg "transmit id=$id png=$(wc -c <"$png" 2>/dev/null | tr -d ' ') c=$c r=$r"
    return 0
}

png_is_gray() {   # $1 = png: rc0 if the image has no color (mean |r-g|+|b-g| == 0 on a thumbnail)
    local d
    d=$(magick "$1" -resize 128x -fx "abs(r-g)+abs(b-g)" -format "%[fx:mean]" info: 2>/dev/null) || return 1
    [[ $d == 0 ]]
}

kitty_encode_strip() {   # $1 = strip index: encode PNG only (no transmit)
    # Near display size (capped at KITTY_MAX_W; the terminal upscales to
    # the placement box, so too small looks blurry, full-width is slow to
    # paint). 8-bit RGBA; compression-level=1
    # plus -strip encodes faster for a few percent more bytes.
    local i=$1 y slice_h dw dh tmppng
    y=$((i * step))
    ((y > max_scroll)) && y=$max_scroll
    slice_h=$view_h
    ((y + slice_h > master_h)) && slice_h=$((master_h - y))
    dw=$strip_w_px
    if ((KITTY_MAX_W > 0 && dw > KITTY_MAX_W)); then dw=$KITTY_MAX_W; fi
    dh=$((slice_h * dw / crop_w)); ((dh < 1)) && dh=1
    tmppng="$GEN_DIR/s-$i.tmp.$BASHPID.png"
    # Gray pages (most text PDFs) encode as 8-bit grayscale PNG: ~1/3
    # the bytes and faster to decode, losslessly. Detected
    # once per page from the first strip's channel statistics.
    local enc_opts=(-depth 8 -define png:color-type=6)
    if [[ ${page_gray[page]:-} == 1 ]]; then
        enc_opts=(-type Grayscale -depth 8 -define png:color-type=0)
    fi
    magick "$master" -crop "${crop_w}x${slice_h}+${x_off}+${y}" +repage \
        -resize "${dw}x${dh}!" "${enc_opts[@]}" \
        -define png:compression-level=1 -strip "$tmppng" \
        2>"$tmp/build.err" || return 1
    mv "$tmppng" "$GEN_DIR/s-$i.png"
    if [[ -z ${page_gray[page]:-} && ${page_gray[page]:-} != 1 ]]; then
        if png_is_gray "$GEN_DIR/s-$i.png"; then page_gray[page]=1; else page_gray[page]=0; fi
    fi
}

build_strip_one() {   # $1 = strip index; synchronous build into GEN_DIR
    local i=$1 y slice_h sh tmppng dw dh kcols krows kid
    y=$((i * step))
    ((y > max_scroll)) && y=$max_scroll
    slice_h=$view_h
    ((y + slice_h > master_h)) && slice_h=$((master_h - y))
    strip_h_px_for "$slice_h"
    sh=$SH_PX
    # Keep tty echo off during the build: keys queued now would otherwise
    # echo garbage onto the screen (they are still buffered and applied).
    stty -echo 2>/dev/null
    if [[ $graphics == kitty ]]; then
        # Encode now, or reuse the background builder's PNG if ready.
        # If the builder is mid-encode on this strip, brief-wait for
        # its file instead of duplicating the work under CPU contention.
        if [[ ! -f $GEN_DIR/s-$i.png && -n $bpid ]]; then
            local _wait
            for ((_wait = 0; _wait < 15; _wait++)); do
                [[ -f $GEN_DIR/s-$i.png ]] && break
                kill -0 "$bpid" 2>/dev/null || break
                sleep 0.02
            done
        fi
        if [[ ! -f $GEN_DIR/s-$i.png ]]; then
            kitty_encode_strip "$i" || { stty echo 2>/dev/null; return 1; }
        fi
        # Cap the placeholder grid to the pane: a grid wider/taller
        # than the pane wraps in tmux and shatters the row mapping.
        kcols=$(((strip_w_px + cell_w - 1) / cell_w))
        ((kcols > cols)) && kcols=$cols
        ((kcols < 1)) && kcols=1
        krows=$(((sh + cell_h - 1) / cell_h))
        ((krows > rows)) && krows=$rows
        ((krows < 1)) && krows=1
        kid=$next_image_id
        ((next_image_id++))
        transmit_kitty_strip "$i" "$kcols" "$krows" "$kid" "$GEN_DIR/s-$i.png" \
            || { stty echo 2>/dev/null; return 1; }
    else
        tmppng="$GEN_DIR/s-$i.tmp.$$.png"
        dw=$strip_w_px dh=$sh
        if ((dw > 1600)); then dw=1600; dh=$((slice_h * dw / crop_w)); ((dh < 1)) && dh=1; fi
        magick "$master" -crop "${crop_w}x${slice_h}+${x_off}+${y}" +repage \
            -resize "${dw}x${dh}!" "$tmppng" \
            2>"$tmp/build.err" || { stty echo 2>/dev/null; return 1; }
        chafa --format=symbols --probe=off --center on --scale max \
            --font-ratio "$cell_w/$cell_h" --size "${cols}x${rows}" "$tmppng" \
            > "$GEN_DIR/s-$i.txt.tmp.$$" 2>"$tmp/build.err" \
            || { stty echo 2>/dev/null; return 1; }
        mv "$GEN_DIR/s-$i.txt.tmp.$$" "$GEN_DIR/s-$i.txt"
        rm -f "$tmppng"
    fi
    stty echo 2>/dev/null
    return 0
}

build_strips_bg() {   # background subshell: bulk-build every strip
    trap - EXIT INT TERM WINCH
    local i
    # Pre-encode PNGs only; the foreground transmits on demand, so
    # scrolling to a ready strip costs just the transmission.
    for ((i = 0; i <= max_i; i++)); do
        [[ -d $GEN_DIR ]] || return 0
        [[ -f $GEN_DIR/s-$i.png ]] || kitty_encode_strip "$i" || true
    done
    return 0
}

ensure_generation() {
    gen_dir
    if [[ $GEN_KEY == "$built_key" ]]; then
        strip_dir=$GEN_DIR
        return 0
    fi
    stop_background
    if (( ${#gen_image_ids[@]} > 0 )); then
        local old_id
        for old_id in "${gen_image_ids[@]}"; do delete_kitty_image "$old_id"; done
        gen_image_ids=()
    fi
    # Keep recent generations' PNGs on disk (LRU, 8): revisiting a
    # zoom/pan position then skips re-encoding. Their sent/meta are
    # invalidated (images were deleted above), so a revisit re-sends.
    local d
    for d in "$tmp"/gen-*; do
        [[ -d $d ]] && rm -f "$d"/*.sent "$d"/*.meta
    done
    mkdir -p "$GEN_DIR" || return 1
    touch "$GEN_DIR"
    local oldgen
    oldgen=$(ls -td "$tmp"/gen-* 2>/dev/null | tail -n +9)
    for d in $oldgen; do
        [[ $d != "$GEN_DIR" && -d $d ]] && rm -rf "$d"
    done
    strip_dir=$GEN_DIR
    built_key=$GEN_KEY
    build_strip_one "$scroll_i" || return 1
    if [[ $graphics != symbols && $max_i -gt 0 ]]; then
        build_strips_bg & bpid=$!
        renice -n 10 -p "$bpid" >/dev/null 2>&1 || true   # background encodes must not starve the foreground
    fi
    return 0
}

ensure_strip() {   # $1 = strip index; build synchronously if missing
    local i=$1
    if [[ $graphics == kitty ]]; then
        [[ -f $strip_dir/s-$i.sent ]] && return 0
    else
        [[ -f $strip_dir/s-$i.txt ]] && return 0
    fi
    build_strip_one "$i"
}

# ---------- drawing --------------------------------------------------------

status_text() {
    cur_top
    local slice_h=$view_h
    ((CUR_TOP + slice_h > master_h)) && slice_h=$((master_h - CUR_TOP))
    local pct=$((master_h > 0 ? (CUR_TOP + slice_h) * 100 / master_h : 100))
    printf 'page %d/%d | zoom %s%% | %d%% | j/k scroll h/l pan +/- zoom 0 reset m/M fit g goto G r reload q quit' \
        "$((page + 1))" "$n_pages" "$zoom" "$pct"
}

draw_kitty() {
    local slice_h=$1
    local meta="$strip_dir/s-$scroll_i.meta"
    [[ -f $meta ]] || return 1
    local kid kcols krows
    read -r kid kcols krows <"$meta"
    strip_h_px_for "$slice_h"
    local col=$(((term_w_px - strip_w_px) / 2 / cell_w + 1))
    local row=$(((term_h_px - SH_PX) / 2 / cell_h + 1))
    ((col < 1)) && col=1
    ((row < 1)) && row=1
    ((krows > ${#DIACRITICS[@]})) && krows=${#DIACRITICS[@]}
    local fgstr pad="" rr cc doclear=0
    printf -v fgstr '\033[38;2;%d;%d;%dm' $((kid >> 16 & 255)) $((kid >> 8 & 255)) $((kid & 255))
    for ((cc = 1; cc < kcols; cc++)); do pad+=$PH; done
    # Clear only when the grid shrank (leftover cells outside a smaller
    # grid would linger); otherwise overwrite in place. Rows are
    # positioned absolutely: printing a full-width row sequentially
    # leaves the cursor in wrap-pending state, and a following \r\n
    # inserts a blank line after every row (seen in the test script).
    if ((kcols < prev_kcols || krows < prev_krows)); then doclear=1; fi
    {
        [[ -z $TMUX ]] && printf '\033[?2026h'
        printf '\033[%d;%dH' "$row" "$col"
        ((doclear)) && printf '\033[2J' && printf '\033[%d;%dH' "$row" "$col"
        for ((rr = 0; rr < krows; rr++)); do
            # First cell of the row carries row/col/id diacritics; the
            # rest inherit (same fg colour), per the kitty spec.
            printf '\033[%d;%dH%s%s%s%s%s' $((row + rr)) "$col" "$fgstr" "$PH" \
                "${DIACRITICS[rr]}" "${DIACRITICS[0]}" "${DIACRITICS[0]}"
            printf '%s' "$pad"
        done
        printf '\033[0m'
        printf '\033[%d;1H\033[2K' "$((rows + 1))"
        status_text
        [[ -z $TMUX ]] && printf '\033[?2026l'
    }
    prev_kcols=$kcols
    prev_krows=$krows
    need_clear=0
    return 0
}

draw_symbols() {
    local frame
    frame=$(cat "$strip_dir/s-$scroll_i.txt") || return 1
    {
        printf '\033[?2026h\033[H'
        ((need_clear)) && printf '\033[2J'
        printf '%s' "$frame"
        printf '\033[%d;1H\033[2K' "$((rows + 1))"
        status_text
        printf '\033[?2026l'
    }
    need_clear=0
    return 0
}

first_draw_logged=0
prev_kcols=0 prev_krows=0
draw() {
    ensure_generation || return 1
    ensure_strip "$scroll_i" || return 1
    cur_top
    local slice_h=$view_h
    ((CUR_TOP + slice_h > master_h)) && slice_h=$((master_h - CUR_TOP))
    local _rc
    if [[ $graphics == kitty ]]; then
        draw_kitty "$slice_h"
    else
        draw_symbols
    fi
    _rc=$?
    if ((_rc == 0 && !first_draw_logged)); then
        first_draw_logged=1
        log_msg "first frame drawn graphics=$graphics strip_w=${strip_w_px} sh=${SH_PX}"
    fi
    return $_rc
}

# ---------- navigation -----------------------------------------------------

go_to() {   # go_to INDEX
    (( $1 == page )) && return 1
    load_page "$1"
}

next() {
    if ((scroll_i < max_i)); then
        ((scroll_i++))
        return 0
    fi
    ((page < n_pages - 1)) && go_to $((page + 1))
}

prev() {
    if ((scroll_i > 0)); then
        ((scroll_i--))
        return 0
    fi
    ((page > 0)) || return 1
    load_page $((page - 1)) || return 1
    scroll_i=$max_i
    return 0
}

pan_right() {
    ((col_i < max_col_i)) || return 1
    ((col_i++))
    clamp_offsets
    return 0
}

pan_left() {
    ((col_i > 0)) || return 1
    ((col_i--))
    clamp_offsets
    return 0
}

prompt_page() {
    local target
    printf '\033[%d;1H\033[2K' "$((rows + 1))"
    tput cnorm
    IFS= read -rp "Go to page (1-$n_pages): " target
    tput civis
    [[ $target =~ ^[0-9]+$ ]] && ((target >= 1 && target <= n_pages)) || return 1
    go_to $((target - 1))
}

# ---------- input ----------------------------------------------------------
# read_action [block|poll] -> ACTION ("" for ESC/unknown), rc 1 on poll-timeout.

ACTION=""
read_action() {
    local key c2 seq c last code rest
    ACTION=""
    if [[ $1 == poll ]]; then
        IFS= read -rsn1 -t 0 key || return 1
    else
        # Poll with a short timeout: bash resumes a blocked read after a
        # trapped SIGWINCH instead of returning, so without this the
        # resize branch in the main loop would only run at the next
        # keypress. Bail out to it as soon as `resized` is set.
        local _rc
        while true; do
            IFS= read -rsn1 -t 0.3 key
            _rc=$?
            (( _rc == 0 )) && break
            ((resized)) && return 1
            (( _rc > 128 )) || return 1
            # Idle wake: check for live reload / sidecar jump. Without
            # this the block read would never return to the main loop
            # while the user is not pressing keys.
            watch_poll
            ((changed)) && return 1
        done
    fi
    if [[ $key != $'\033' ]]; then
        ACTION=$key
        return 0
    fi
    IFS= read -rsn1 -t 1 c2 || return 0        # bare ESC: ignore
    [[ $c2 == '[' ]] || return 0               # Alt+key etc: ignore
    seq=""
    while IFS= read -rsn1 -t 1 c; do
        seq+=$c
        case $c in [A-Za-z~]) break ;; esac
    done
    if [[ $seq == \<* ]]; then                 # SGR mouse: <button;x;yM/m
        rest=${seq#<}
        code=${rest%%;*}
        case $code in
            64) ACTION=wheel_up ;;
            65) ACTION=wheel_down ;;
            66) ACTION=pan_left ;;
            67) ACTION=pan_right ;;
        esac
        return 0
    fi
    last=${seq: -1}
    case $last in
        A) ACTION=k ;;
        B) ACTION=j ;;
        C) ACTION=l ;;
        D) ACTION=h ;;
    esac
    return 0
}

apply_action() {   # sets changed=1 when a redraw is needed
    changed=0
    case $ACTION in
        j | ' ' | wheel_down) next && changed=1 ;;
        k | wheel_up) prev && changed=1 ;;
        l | pan_right) pan_right && changed=1 ;;
        h | pan_left) pan_left && changed=1 ;;
        + | =) zoom_step_in && changed=1 ;;
        - | _) zoom_step_out && changed=1 ;;
        0) reset_view && changed=1 ;;
        m) fit_height && changed=1 ;;
        M) fit_width && changed=1 ;;
        g) prompt_page && changed=1 ;;
        G) go_to $((n_pages - 1)) && changed=1 ;;
        [1-9]) ((ACTION <= n_pages)) && go_to $((ACTION - 1)) && changed=1 ;;
        r) pending_stamp=$(file_stamp); do_reload && changed=1 ;;
        q) exit 0 ;;
    esac
}

# ---------- live reload (latexmk/VimTeX) -----------------------------------
# Poll the PDF stamp and the "<file>.page" sidecar from the main loop.
# On a settled change: drop all cached rasters/generations, re-read the
# page count, reload the current page preserving view fraction, redraw.
# A half-written PDF (pdfinfo fails) is ignored and retried next poll,
# so the last good frame stays on screen through a compile.

file_stamp() {
    stat -f '%m-%z' "$file" 2>/dev/null || stat -c '%Y-%s' "$file" 2>/dev/null || echo none
}

read_sidecar() {
    local v=""
    [[ -f $file.page ]] || return 0
    IFS= read -r v <"$file.page" 2>/dev/null || return 0
    printf '%s' "$v" | tr -d ' \t\r\n'
}

do_reload() {   # pending_stamp holds the stamp being adopted
    local new_pages
    new_pages=$(pdfinfo "$file" 2>/dev/null | awk '/^Pages:/ {print $2}')
    [[ $new_pages =~ ^[0-9]+$ ]] || return 1
    ((new_pages < 1)) && return 1
    capture_fraction
    n_pages=$new_pages
    ((page > n_pages - 1)) && page=$((n_pages - 1))
    stop_background
    rm -f "$tmp"/page-*.ppm "$tmp"/page-*.png 2>/dev/null
    dims=(); page_gray=(); built_key=""; strip_dir=""
    if (( ${#gen_image_ids[@]} > 0 )); then
        local _id
        for _id in "${gen_image_ids[@]}"; do delete_kitty_image "$_id"; done
        gen_image_ids=()
    fi
    rm -rf "$tmp"/gen-* 2>/dev/null
    load_page "$page" || return 1
    restore_fraction
    need_clear=1
    stamp=$pending_stamp; pending_stamp=""; pending_count=0
    log_msg "live-reload pages=$n_pages page=$((page + 1))"
    changed=1
    return 0
}

watch_poll() {   # sets changed=1 when a reload or page jump happened
    local cur side
    cur=$(file_stamp)
    if [[ $cur != "$stamp" ]]; then
        if [[ $cur == "$pending_stamp" ]]; then
            ((++pending_count))
        else
            pending_stamp=$cur; pending_count=0; return 0
        fi
        ((pending_count >= 2)) || return 0   # require ~0.6s stable (compile debounce)
        do_reload || return 0                # partial write: retry next poll
    fi
    side=$(read_sidecar)
    if [[ -n $side && $side != "$last_sidecar" ]]; then
        last_sidecar=$side
        if [[ $side =~ ^[0-9]+$ ]] && ((side >= 1 && side <= n_pages && side - 1 != page)); then
            go_to $((side - 1)) && changed=1
        fi
    fi
}

# ---------- main -----------------------------------------------------------

draw_or_die() {
    draw && return 0
    local err
    err=$(cat "$tmp/build.err" 2>/dev/null)
    log_msg "draw failed: ${err:-unknown error}"
    trap - EXIT INT TERM
    cleanup
    printf 'pdfview: render failed: %s\n' "${err:-unknown error}" >&2
    exit 1
}

refresh_term_size
detect_pixel_size || detect_cell_size  # before the alternate screen, so replies can't leak into it
initial_page=0
last_sidecar=$(read_sidecar)
if [[ $last_sidecar =~ ^[0-9]+$ ]] && ((last_sidecar >= 1 && last_sidecar <= n_pages)); then
    initial_page=$((last_sidecar - 1))   # follow nvim cursor page on startup
fi
load_page "$initial_page" || exit 1
stamp=$(file_stamp); pending_stamp=""; pending_count=0

if [[ $graphics == kitty ]]; then
    # No alternate screen / mouse reporting / cursor-hide in kitty
    # mode. Draws are cursor-addressed at the frame origin, so the
    # normal screen does not scroll. Mouse wheel then falls back to
    # tmux copy-mode scrolling.
    :
else
    tput smcup
    tput civis
    printf '\033[?1000h\033[?1006h'        # mouse reporting (wheel), SGR encoding
fi

# Some terminals drop output sent right after switching to the alternate
# screen, which shows up as a blank first frame. Let it settle, paint, then
# paint again in place (no clear, so identical content overdraws invisibly).
# Kitty mode uses no alternate screen, so skip the settle delay there.
[[ $graphics == kitty ]] || sleep 0.1
draw_or_die
# Second identical draw (for terminals that drop the first frame after
# smcup) -- except in kitty mode, where re-emitting the whole placeholder
# grid just makes the terminal re-composite the image: a visible blink.
if [[ $graphics != kitty ]]; then
    sleep 0.2
    draw_or_die
fi

while :; do
    changed=0
    ACTION=""
    if read_action block; then
        apply_action
        # Coalesce key repeat: apply everything already queued (held keys,
        # wheel bursts) and paint only the final position, so the display
        # never lags behind the input queue.
        while read_action poll; do
            apply_action
        done
    fi
    resized_was=0
    if ((resized)); then
        resized=0
        resized_was=1
        capture_fraction
        refresh_term_size
        detect_pixel_size || true
        update_geometry
        restore_fraction
        need_clear=1
        changed=1
    fi
    watch_poll   # live reload on file change / "<file>.page" sidecar jump
    if ((changed)); then
        draw_or_die
        # After a resize, tmux's client-diff may skip cells it believes
        # are already displayed, but the placeholder compositing diverged
        # during the reflow (blank/garbled rows). Force a full client
        # redraw now that the new-size image has been transmitted.
        if ((resized_was)) && [[ -n ${TMUX:-} ]]; then
            tmux refresh-client 2>/dev/null || true
        fi
    fi
done
