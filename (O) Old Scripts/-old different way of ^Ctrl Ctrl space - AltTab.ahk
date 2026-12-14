^Space::WinSet, AlwaysOnTop,,A

~Ctrl::
    KeyWait, Ctrl, T.2
    if !ErrorLevel
        KeyWait, Ctrl, T.2
        if !ErrorLevel
            fCtrl2:=1
Return
~Ctrl Up::fCtrl2:=0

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