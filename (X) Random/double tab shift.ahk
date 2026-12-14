*~LShift::sin_dub_trip("", ["send_it", "+^{Left}"], ["send_it", "+{Home}"])
*~LShift Up::sin_dub_trip("", "", "", 1)
*~RShift::sin_dub_trip("", ["send_it", "+^{Right}"], ["send_it", "+{End}"])
*~RShift Up::sin_dub_trip("", "", "", 1)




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