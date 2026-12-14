$Tab::
    KeyWait, Tab, T1
    if ErrorLevel {
        Send !^{Tab}
        KeyWait, Tab
        WinWait, Task Switching ahk_exe explorer.exe
        StartTime := A_TickCount
        SetTimer, WatchTab, 10
    } else {
        Send {Tab}
    }
Return

WatchTab:
    if WinActive("Task Switching ahk_exe explorer.exe")
    && GetKeyState("Tab", "P") {
            StartTime := A_TickCount
    }
    if !WinActive("Task Switching ahk_exe explorer.exe")
        SetTimer,, Off
    if (A_TickCount - StartTime > 9300) {
        if WinActive("Task Switching ahk_exe explorer.exe")
            Send {Enter}
        SetTimer,, Off
    }
Return