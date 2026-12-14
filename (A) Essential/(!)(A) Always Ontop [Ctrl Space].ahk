^SPACE:: Winset, Alwaysontop, , A   ;ctrl + space
Return



















/*
^Space::toggle_always_on_top()
^+Space::set_all_to_normal()

toggle_always_on_top() {
    Static window_list := {}  ; Use an associative array to track AOT windows
    id := WinExist("A")       ; Get the active window's ID
    if (window_list.HasKey(id)) {  ; If the window is already AOT
        WinSet, AlwaysOnTop, Off, ahk_id %id%  ; Turn off AOT
        window_list.Delete(id)   ; Remove window from the list
    } else {
        WinSet, AlwaysOnTop, On, ahk_id %id%  ; Set AOT
        window_list[id] := true  ; Add window to the list
    }
}

set_all_to_normal() {
    Static window_list := {}  ; Same associative array
    for id, _ in window_list {
        WinSet, AlwaysOnTop, Off, ahk_id %id%  ; Turn off AOT for all windows
    }
    window_list := {}  ; Clear the list
}
