tell application "Safari"
    set _window_count to count windows
    set _tab_count to 0

    repeat with _w in every window
        set _tab_count to _tab_count + (count tabs of _w)
    end repeat

    set _msg to _window_count & " window(s) containing " & _tab_count & " tab(s)." as string

    display alert ¬
        "Are you sure you want to quit Safari?" message _msg ¬
        buttons {"􀆧 Cancel", "􀅇 Quit"} ¬
        cancel button "􀆧 Cancel" ¬
        giving up after 60

    if button returned of result is "􀅇 Quit" then
        quit
    end if
end tell
