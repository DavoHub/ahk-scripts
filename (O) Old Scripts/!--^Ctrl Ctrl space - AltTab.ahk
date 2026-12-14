#InstallKeybdHook

~Ctrl::                  
  KeyWait Ctrl,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Ctrl,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fCtrl2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Ctrl Up::fCtrl2:=0       ;Reset double-tap flag on release


;in its own script lol
; Always onTop
;^SPACE:: Winset, Alwaysontop, , A   ;ctrl + space
;Return



#If fCtrl2    

    *<^Space::
        if !WinExist("Task Switching ahk_exe explorer.exe") {
            Send !^{Tab}
            SetTimer, waitForfCtrl2End, 100
        } else {
            if GetKeyState("Shift", "P")
                Send {Left}
            else
                Send {Right}
        }
    Return

    waitForfCtrl2End:
    if !fCtrl2 {
        Send {Enter}
        SetTimer,, Off
    }
    Return


#If