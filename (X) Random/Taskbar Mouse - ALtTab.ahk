#If MouseIsOver("ahk_class Shell_TrayWnd")

    *WheelDown::
    *WheelUp::
        if !(WinExist("Task Switching ahk_exe explorer.exe")) {
            Send {Alt Down}{Tab}
            SetTimer, WatchMouseOverTaskbar, 100
        }
        if InStr(A_ThisHotkey, "Down")
            Send {Blind}{Tab}
        else if InStr(A_ThisHotkey, "Up")
            Send {Blind}{Shift Down}{Tab}{Shift Up}
    Return

    WatchMouseOverTaskbar:
        if !MouseIsOver("ahk_class Shell_TrayWnd") {
            Send {Alt Up}
            SetTimer,, Off
        }
    Return

#If

MouseIsOver(WinTitle) {
    MouseGetPos,,, Win
    return WinExist(WinTitle . " ahk_id " . Win)
}