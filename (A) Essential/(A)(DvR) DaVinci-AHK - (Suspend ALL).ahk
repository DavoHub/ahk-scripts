 ;=== make icon red ===;
;===
#Persistent		; do not remove this, if you do script wont work.
    Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)
    

    






; Initialize variables
gmodActive := false

; Set timer to periodically check if GMod is active
SetTimer, CheckGModStatus, 1000  ; Check every 1 second (adjust as needed)

CheckGModStatus:
{
    ; Check if GMod is currently active
    IfWinActive, ahk_exe Resolve.exe
    {
        ; GMod is currently active
        If (!gmodActive)  ; If GMod was previously inactive
        {
			DetectHiddenWindows, On 
			WinGet, List, List, ahk_class AutoHotkey 
			Loop %List% 
			  { 
				WinGet, PID, PID, % "ahk_id " List%A_Index% 
				If ( PID <> DllCall("GetCurrentProcessId") ) 
					 PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index% 
			  }
			;return

            gmodActive := true  ; Update status
        }
    }
    Else
    {
        ; GMod is not active
        If (gmodActive)  ; If GMod was previously active
        {	
			DetectHiddenWindows, On 
			WinGet, List, List, ahk_class AutoHotkey 
			Loop %List% 
			  { 
				WinGet, PID, PID, % "ahk_id " List%A_Index% 
				If ( PID <> DllCall("GetCurrentProcessId") ) 
					 PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index% 
			  }
			;return

            gmodActive := false  ; Update status
        }
    }
    return
}






;============================;
#IfWinActive ahk_exe Resolve.exe
;============================;
;===				      ===;
;=== Davinchi-AHK SCRIPTS ===;
;===			     	  ===;
;============================;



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
;=== DAVINCI-AHK SCRIPTS ===;
;===				     ===;
;===========================;


;=== 2W and 3E ===;
;===







