DllCall("wtsapi32.dll\WTSRegisterSessionNotificationEx", "Ptr", 0, "Ptr", A_ScriptHwnd, "UInt", 1)
OnMessage(0x02B1, "WM_WTSSESSION_CHANGE")

WM_WTSSESSION_CHANGE(wParam, lParam) {
    static WTS_SESSION_UNLOCK := 0x8
    if (wParam = WTS_SESSION_UNLOCK) {
        
        ;; do this when user logs in
        Msgbox Welcome back
    }
}  