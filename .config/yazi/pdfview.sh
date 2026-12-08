#!/usr/bin/env bash
# pdfview - minimal terminal PDF viewer (pdftoppm + ImageMagick + chafa)
#
# Keys:  j / space / down   next (scrolls in width mode, then next page)
#        k / up             previous
#        +                  fit width (fills the screen vertically, scrollable)
#        -                  fit height (whole page)
#        g                  go to page      1-9 / 0   jump to page / last page
#        q                  quit

DPI=120
SCROLL_ROWS=15   # scroll step in terminal rows (smaller = finer scrolling)

# ---------- setup ----------------------------------------------------------

file=$1
if [[ -z $file || ! -f $file ]]; then
    printf 'Usage: %s file.pdf\n' "${0##*/}" >&2
    exit 1
fi

for cmd in pdfinfo pdftoppm magick chafa stty; do
    command -v "$cmd" >/dev/null || { printf 'Missing dependency: %s\n' "$cmd" >&2; exit 1; }
done

n_pages=$(pdfinfo "$file" 2>/dev/null | awk '/^Pages:/ {print $2}')
if [[ ! $n_pages =~ ^[0-9]+$ ]] || ((n_pages < 1)); then
    printf 'Could not read PDF page count\n' >&2
    exit 1
fi

tmp=$(mktemp -d)

cleanup() {
    rm -rf "$tmp"
    tput cnorm
    tput rmcup
}
trap cleanup EXIT
trap 'exit 130' INT TERM
trap 'resized=1' WINCH

# ---------- state ----------------------------------------------------------

page=0          # zero-based page index
mode=height     # height | width
scroll_i=0      # scroll position in steps (width mode only)
resized=0
need_clear=1    # full-screen clear only when the picture's position/size changes
dims=()         # cached "w h" per page
built=-1        # page whose scroll strips exist in $tmp (-1 = none)

page_w=0 page_h=0       # pixel size of the current page image
cols=0 rows=0           # drawable terminal area (last line is the status bar)
view_h=0 step=1         # width-mode viewport height / scroll step, in page pixels
max_scroll=0 max_i=0    # largest scroll offset in pixels / in steps
cell_w=1 cell_h=2       # terminal cell aspect (detected, see below)

# ---------- terminal geometry ---------------------------------------------

# Ask the terminal for its real cell size (CSI 16 t). Falls back to 1:2,
# which is what most fonts look like. A wrong ratio is what leaves blank
# bands above/below the page in fit-width mode, so detecting it matters.
detect_cell_size() {
    local reply re=$'\\[6;([0-9]+);([0-9]+)' wait=0.2
    ((BASH_VERSINFO[0] < 4)) && wait=1    # bash 3.2 (macOS) has no fractional timeouts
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

# Page-dependent geometry. Integer math only, so no processes are spawned.
update_geometry() {
    # Height (in page pixels) of a full-width slice whose aspect ratio
    # matches the terminal area exactly, so chafa fills every row.
    view_h=$(( (page_w * rows * cell_h + cols * cell_w / 2) / (cols * cell_w) ))
    ((view_h < 1)) && view_h=1
    ((view_h > page_h)) && view_h=$page_h
    max_scroll=$((page_h - view_h))

    # One scroll step = SCROLL_ROWS terminal rows' worth of page pixels.
    step=$((view_h * SCROLL_ROWS / rows))
    ((step < 1)) && step=1
    max_i=$(((max_scroll + step - 1) / step))
    ((scroll_i > max_i)) && scroll_i=$max_i
    return 0
}

# ---------- pages ----------------------------------------------------------

# load_page INDEX  - rasterize (once) and read the size of a page
load_page() {
    page=$1
    png="$tmp/page-$((page + 1)).png"
    if [[ ! -f $png ]]; then
        pdftoppm -f "$((page + 1))" -l "$((page + 1))" -r "$DPI" \
            -singlefile -png "$file" "${png%.png}" >/dev/null 2>&1 || {
            printf 'pdftoppm failed on page %d\n' "$((page + 1))" >&2; return 1; }
    fi
    if [[ -z ${dims[page]:-} ]]; then   # one magick call per page, ever
        page_h=
        read -r page_w page_h < <(magick identify -format '%w %h\n' "$png")   # may return 1 if no final newline
        [[ $page_w =~ ^[0-9]+$ && $page_h =~ ^[0-9]+$ ]] || {
            printf 'magick identify failed on %s\n' "$png" >&2; return 1; }
        dims[page]="$page_w $page_h"
    fi
    page_w=${dims[page]% *} page_h=${dims[page]#* }
    scroll_i=0
    need_clear=1
    update_geometry
    return 0
}

# Pre-cut every scroll position of the current page with ONE magick process,
# so scrolling never has to wait on a crop.
build_strips() {
    ((built == page)) && return 0
    rm -f "$tmp"/s-*.png
    local args=() i y
    for ((i = 0; i <= max_i; i++)); do
        y=$((i * step))
        ((y > max_scroll)) && y=$max_scroll
        args+=('(' +clone -crop "${page_w}x${view_h}+0+${y}" +repage
               +write "$tmp/s-$i.png" +delete ')')
    done
    magick "$png" -define png:compression-level=1 "${args[@]}" null: || return 1
    built=$page
    return 0
}

# ---------- drawing --------------------------------------------------------

draw() {
    local img=$png frame
    if [[ $mode == width ]]; then
        build_strips || return 1
        img="$tmp/s-$scroll_i.png"
    fi

    # Render off-screen first, then paint the whole frame in one write,
    # wrapped in synchronized-update markers (ignored by terminals without
    # support). No per-frame clear, so nothing flashes blank between frames.
    frame=$(chafa --center on --scale max \
        --font-ratio "$cell_w/$cell_h" --size "${cols}x${rows}" "$img") || return 1

    {
        printf '\033[?2026h\033[H'
        ((need_clear)) && printf '\033[2J'
        printf '%s' "$frame"
        printf '\033[%d;1H\033[2K' "$((rows + 1))"
        printf 'page %d/%d | %s | + fit width | - fit height | j/k navigate | g goto | q quit' \
            "$((page + 1))" "$n_pages" "$mode"
        printf '\033[?2026l'
    }
    need_clear=0
    return 0
}

# ---------- navigation -----------------------------------------------------

# Each returns 0 if something changed (needs a redraw).

go_to() {   # go_to INDEX
    (($1 == page)) && return 1
    load_page "$1"
}

next() {
    if [[ $mode == width ]] && ((scroll_i < max_i)); then
        scroll_i=$((scroll_i + 1))
        return 0
    fi
    ((page < n_pages - 1)) && go_to $((page + 1))
}

prev() {
    if [[ $mode == width ]] && ((scroll_i > 0)); then
        scroll_i=$((scroll_i - 1))
        return 0
    fi
    ((page > 0)) || return 1
    load_page $((page - 1)) || return 1
    [[ $mode == width ]] && scroll_i=$max_i
    return 0
}

set_mode() {
    [[ $mode == "$1" ]] && return 1
    mode=$1
    scroll_i=0
    need_clear=1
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

# ---------- main -----------------------------------------------------------

refresh_term_size
detect_cell_size                       # before the alternate screen, so the reply can't leak into it
load_page 0 || exit 1

tput smcup
tput civis

# Some terminals drop output sent right after switching to the alternate
# screen, which shows up as a blank first frame. Let it settle, paint, then
# paint again in place (no clear, so identical content overdraws invisibly).
sleep 0.1
draw || exit 1
sleep 0.2
draw || exit 1

dirty=0
while :; do
    key=
    IFS= read -rsn1 key   # a SIGWINCH interrupts this and falls through to the resize check
    changed=0

    # Arrow keys arrive as ESC [ A/B
    if [[ $key == $'\033' ]]; then
        IFS= read -rsn2 -t 1 seq
        case $seq in
            '[A') key=k ;;
            '[B') key=j ;;
        esac
    fi

    case $key in
        j | ' ')   next && changed=1 ;;
        k)         prev && changed=1 ;;
        + | =)     set_mode width && changed=1 ;;
        -)         set_mode height && changed=1 ;;
        [1-9])     ((key <= n_pages)) && go_to $((key - 1)) && changed=1 ;;
        0)         go_to $((n_pages - 1)) && changed=1 ;;
        g)         prompt_page && changed=1 ;;
        q)         exit 0 ;;
    esac

    if ((resized)); then
        resized=0
        refresh_term_size
        update_geometry
        built=-1
        need_clear=1
        changed=1
    fi

    ((changed)) && dirty=1

    # If more keys are already queued (key repeat), handle them first and
    # paint only the final position, so the display never lags behind.
    if ((dirty)) && ! { read -t 0 -rs; } 2>/dev/null; then
        draw || exit 1
        dirty=0
    fi
done
