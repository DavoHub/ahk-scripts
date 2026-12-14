;------------------------------------------------------------------------------
; Settings
;------------------------------------------------------------------------------
#NoEnv ; For security, performance and compatibility
#SingleInstance force
SendMode Input ; Recommended for better speed and reliability
#MaxHotkeysPerInterval 99999

#If MouseIsOver("ahk_class Shell_TrayWnd")
LButton::Send ^{LButton}
#If
t:
  MouseGetPos ,,,,CTB
Return


MouseIsOver(WinTitle) {
    MouseGetPos,,, Win
    return WinExist(WinTitle . " ahk_id " . Win)
}
















/*
#Persistent
SetTimer t,% (f:=!f)?"50":"Off"
#If (CTB="MSTaskListWClass1")
LButton::Send ^{LButton}
#If
t:
  MouseGetPos ,,,,CTB
Return
*/