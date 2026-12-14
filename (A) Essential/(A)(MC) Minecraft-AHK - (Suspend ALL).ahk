;=== make icon red ===;
#Persistent ; do not remove this, if you do script wont work.
Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)

; Initialize variables
gmodActive := false
; Set timer to periodically check if GMod is active
SetTimer, CheckGModStatus, 1000 ; Check every 1 second (adjust as needed)

CheckGModStatus:
    ; Check if GMod is currently active
    IfWinActive, ahk_exe javaw.exe
    {
        ; GMod is currently active
        SetCapsLockState, Off
        If (!gmodActive) ; If GMod was previously inactive
        {
            RunOnce()
            DetectHiddenWindows, On
            WinGet, List, List, ahk_class AutoHotkey
            Loop %List%
            {
                WinGet, PID, PID, % "ahk_id " List%A_Index%
                If ( PID <> DllCall("GetCurrentProcessId") )
                    PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index%
            }
            gmodActive := true ; Update status
        }
    }
    Else
    {
        ; GMod is not active
        If (gmodActive) ; If GMod was previously active
        {
            DetectHiddenWindows, On
            WinGet, List, List, ahk_class AutoHotkey
            Loop %List%
            {
                WinGet, PID, PID, % "ahk_id " List%A_Index%
                If ( PID <> DllCall("GetCurrentProcessId") )
                    PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index%
            }
            gmodActive := false ; Update status
        }
    }
return

RunOnce()
{
    SysGet, MonitorCount, MonitorCount ; Get the total number of monitors connected
    if (MonitorCount = 1)
    {
        Sleep, 10 ; Do nothing if only one monitor is active
        return
    }
   
    ; Detect if OBS is running
    if WinExist("ahk_exe obs64.exe")
    {
        WinGet, obs_hwnd, ID, ahk_exe obs64.exe ; Get OBS window handle
        if (obs_hwnd)
        {
            ; Check if OBS is minimized
            WinGet, winState, MinMax, ahk_id %obs_hwnd%
            if (winState == -1)
            {
                ; Unminimize without activating: SW_SHOWNOACTIVATE = 4
                DllCall("ShowWindow", "Ptr", obs_hwnd, "Int", 4)
                Sleep, 50 ; Allow time for the window to restore
                WinGet, winState, MinMax, ahk_id %obs_hwnd%
            }
           
            ; Bring OBS to the top without activating it using SetWindowPos
            HWND_TOPMOST := -1
            HWND_NOTOPMOST := -2
            SWP_NOMOVE := 0x0002
            SWP_NOSIZE := 0x0001
            SWP_NOACTIVATE := 0x0010
           
            ; Make OBS topmost without activating
            DllCall("SetWindowPos", "Ptr", obs_hwnd, "Ptr", HWND_TOPMOST, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE)
            Sleep, 50
            ; Remove the topmost flag (while keeping the window order as desired)
            DllCall("SetWindowPos", "Ptr", obs_hwnd, "Ptr", HWND_NOTOPMOST, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE)
        }
    }
}
               
;============================;
#IfWinActive ahk_exe javaw.exe ;<= CHANGE THIS
;=============================;
;=== ===;
;== Minecraft-AHK SCRIPTS ==;
;=== ===;
;=============================;
;=ShiftCapslock - AltTab=;
;=
Lshift & capslock::Alttab
#If WinExist("Task Switching ahk_exe explorer.exe")
a::Left
q::Left
return


Capslock & Left::
  WinGetTitle, Title, A
  WinSet, ExStyle, ^0x80, %Title%
  Send {LWin down}{Ctrl down}{Left}{Ctrl up}{LWin up}
  sleep, 50
  WinSet, ExStyle, ^0x80, %Title%
  WinActivate, %Title%
Return

Capslock & Right::
  WinGetTitle, Title, A
  WinSet, ExStyle, ^0x80, %Title%
  Send {LWin down}{Ctrl down}{Right}{Ctrl up}{LWin up}
  sleep, 50
  WinSet, ExStyle, ^0x80, %Title%
  WinActivate, %Title%
Return





;(A) Mouse Side Buttons.ahk
XButton2::alt            ;top
XButton1::ctrl        ;bottom
;====XButton2 - Top one================================================================
XButton2 & WheelUp::Volume_Up
XButton2 & WheelDown::Volume_Down

XButton2 & MButton::Send {Space} ;middle

XButton2 & WheelLeft::Send {left}
XButton2 & WheelRight::Send {right}
;===
XButton1 & WheelUp::Send {Ctrl down}{WheelUp}{Ctrl up}
Return
XButton1 & WheelDown::Send {Ctrl down}{WheelDown}{Ctrl up}
Return

XButton1 & MButton::Send {Space} ;middle

XButton1 & WheelRight::Send {Alt down}{WheelUp}{Alt up}
Return
XButton1 & WheelLeft::Send {Alt down}{WheelDown}{Alt up}
Return










;===========================;
#IfWinActive ahk_class Qt5152QWindowIcon ahk_exe Resolve.exe
;===========================;
;===				     ===;
;=== MC-AHK SCRIPTS ===;
;===				     ===;
;===========================;


;=== 2W and 3E ===;
;===







