capslock & tab::
{
        Send !^{Tab}
        KeyWait, tab
        WinWait, Task Switching ahk_exe explorer.exe
        StartTime := A_TickCount
        SetTimer, WatchTab, 10
    }
Return

WatchTab:
    if WinActive("Task Switching ahk_exe explorer.exe")
    && GetKeyState("tab", "P") {
            StartTime := A_TickCount
    }
    if !WinActive("Task Switching ahk_exe explorer.exe")
        SetTimer,, Off
    if (A_TickCount - StartTime > 930) {
        if WinActive("Task Switching ahk_exe explorer.exe")
            Send {Enter}
        SetTimer,, Off
    }
Return