; Adding utility to lshift, rshift, and capslock
; Double tap lshfit to select text to the left/right
; Triple tap to select to the beginning/end of the line
#SingleInstance Force
Return

; Shift keys
; Single tap - Shift works as normal.
; Double tap - Highlight the word left (LShift) or right (RShift) of the cursor.
; Triple tap - Highlight from current spot to home (LShift) or end (RShift) of the line.
*~LShift::sin_dub_trip("", ["send_it", "+^{Left}"], ["send_it", "+{Home}"])
*~LShift Up::sin_dub_trip("", "", "", 1)
*~RShift::sin_dub_trip("", ["send_it", "+^{Right}"], ["send_it", "+{End}"])
*~RShift Up::sin_dub_trip("", "", "", 1)

; CapsLock key
; Single tap - Dead key. Allows it to be used as another modifier (cursor control keys included)
; Double tap - Toggle capslock so we don't lose our capslock functionality.
; Triple tap - The "I clearly need to look like I was working even though I was on reddit" emergency button
; That triple tap hotkey COULD save your job! :P
*CapsLock::sin_dub_trip("", "caps_toggle", "work_mode")
*CapsLock Up::sin_dub_trip("", "caps_toggle", "work_mode", 1)

; Quick cursor control keys with capslock
; Modifier keys do work with these hotkeys
; When capslock is held
; i j k l = up left down right 
; u o = PageUp PageDown
; , . = Home End 
;   ; = Delete
#If GetKeyState("CapsLock", "P")
*i::key_with_mods("up")
*j::key_with_mods("left")
*k::key_with_mods("down")
*l::key_with_mods("right")
*u::key_with_mods("pgup")
*o::key_with_mods("pgdn")
*,::key_with_mods("home")
*.::key_with_mods("end")
*;::key_with_mods("delete")
#If

key_with_mods(key) {
    mods := (GetKeyState("Shift"  , "P") ? "+" : "")
         .  (GetKeyState("Alt"    , "P") ? "!" : "")
         .  (GetKeyState("LWin"   , "P") ? "#" : "")
         .  (GetKeyState("Control", "P") ? "^" : "")
    SendInput, % mods "{" key "}"
}

caps_toggle() {
    SetCapsLockState, % GetKeyState("CapsLock", "T") ? "Off" : "On"
}

send_it(key_str) {
    SendInput, % key_str
}

sin_dub_trip(single:="", double:="", triple:="", release:=0)
{
    Static tap_obj := {}
         , lock := 0
         , tap_delay := 300
    
    If (release) {
        lock := 0
        Return
    }
    
    If lock
        Return
    lock := 1
    
    ; This is where we individualize taps
    ; If it doesn't exist int he tap object, add it and default vars to 0
    If !tap_obj.HasKey(A_ThisHotkey)
        tap_obj[A_ThisHotkey] := {last: 0, last_last:0}
    
    ; This is coded a bit weird but demonstrates how to call a function with a string
    ; as well as passing in and using an object
    ; Either way, it's using function association with the single/double/triple tap action
    ; Normally, this would be coded in a more standardized way so don't get scared by this!
    If (A_TickCount - tap_obj[A_ThisHotkey].last < tap_delay) {
        If (tap_obj[A_ThisHotkey].last - tap_obj[A_ThisHotkey].last_last < tap_delay)
            ; If triple is an object, it's shift
            If IsObject(triple)
                ; The first param is the function name so save it
                fn := triple.1
                ; Call the function and use the 2nd index b/c it has the params
                , %fn%(triple.2)
            ; If not an object, it's the text name of a function so call it dynamically
            Else %triple%()
        Else
            If IsObject(double)
                fn := double.1
                , %fn%(double.2)
            Else %double%()
    }
    
    ; Updating is a little different because of the object but still the same idea
    tap_obj[A_ThisHotkey].last_last := tap_obj[A_ThisHotkey].last
    tap_obj[A_ThisHotkey].last := A_TickCount
}











; A little something I threw together ^_^
; Mutes your system, minimizes all windows,
; launches a stock page and calculator to give the illusion of work,
; and hides the taskbar so no one can see the 20 reddit tabs,
; 10 AHK docs tabs, and 9 youtube tabs open. (No, seriously, why 9 youtube tabs??)
; Running this again will unmute the computer, restore the taskbar, and close calc
work_mode()
{
    Static toggle   := 0
         , calc_pid := 0
         , last_vol := 0
    toggle := !toggle
    If toggle
    {
        SoundGet, last_vol
        SoundSet, 0
        WinMinimizeAll
        WinHide, ahk_class Shell_TrayWnd
        WinHide, ahk_class Shell_SecondaryTrayWnd
        Run, % "https://www.marketwatch.com/investing/index/djia"
        WinMaximize
        Run, calc.exe, , , pid
            calc_pid := pid
    }Else {
        WinClose, % "ahk_pid " calc_pid
        WinShow, ahk_class Shell_TrayWnd
        WinShow, ahk_class Shell_SecondaryTrayWnd
        SoundSet, % last_vol
    }
}