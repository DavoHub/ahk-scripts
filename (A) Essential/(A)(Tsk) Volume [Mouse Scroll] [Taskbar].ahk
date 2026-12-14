;------------------------------------------------------------------------------
; Settings
;------------------------------------------------------------------------------
#NoEnv ; For security, performance and compatibility
#SingleInstance force
SendMode Input ; Recommended for better speed and reliability
#MaxHotkeysPerInterval 99999

#If MouseIsOver("ahk_class Shell_TrayWnd")
WheelUp::Send {Volume_Up}
WheelDown::Send {Volume_Down}

XButton2 & WheelLeft::Send        {Media_Prev}
XButton2 & WheelRight::Send       {Media_Next}

MouseIsOver(WinTitle) {
    MouseGetPos,,, Win
    return WinExist(WinTitle . " ahk_id " . Win)
}