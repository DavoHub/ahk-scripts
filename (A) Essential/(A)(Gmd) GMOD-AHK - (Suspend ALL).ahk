;=== make icon red ===;
;===
#Persistent		; do not remove this, if you do script wont work.
    Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)
    

    

;\/
;scroll down to bottom for the actual stuff
;/\



; Initialize variables
gmodActive := false

; Set timer to periodically check if GMod is active
SetTimer, CheckGModStatus, 1000  ; Check every 1 second (adjust as needed)

#Persistent
Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)

gmodActive := false
SetTimer, CheckGModStatus, 1000  ; Check every 1 second

CheckGModStatus:
{
    ; Check if GMod is currently active
    IfWinActive, ahk_exe gmod.exe
    {
        ; GMod is currently active
        SetCapsLockState, Off ;---NEW
        If (!gmodActive)  ; If GMod was previously inactive
        {
			RunOnce() ;===BRUHBRUHBRUBHRUBHRUBHRUHBRUHB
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




RunOnce()
{
    SysGet, MonitorCount, MonitorCount  ; Get the total number of monitors connected
    if (MonitorCount = 1)
    {
        Sleep, 10  ; Do nothing if only one monitor is active
        return
    }
    
    ; Detect if OBS is running
    if WinExist("ahk_exe obs64.exe")
    {
        WinGet, obs_hwnd, ID, ahk_exe obs64.exe  ; Get OBS window handle
        if (obs_hwnd)
        {
            ; Check if OBS is minimized
            WinGet, winState, MinMax, ahk_id %obs_hwnd%
            if (winState == -1)
            {
                ; Unminimize without activating: SW_SHOWNOACTIVATE = 4
                DllCall("ShowWindow", "Ptr", obs_hwnd, "Int", 4)
                Sleep, 50  ; Allow time for the window to restore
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


                









;========================;
#IfWinActive ahk_class Valve001 ahk_exe gmod.exe
;========================;
;===				  ===;
;=== GMOD-AHK SCRIPTS ===;
;===				  ===;
;========================;


;=== ShiftCapslock - AltTab ===;
;===
Lshift & capslock::Alttab

#If WinExist("Task Switching ahk_exe explorer.exe")
a::Left
q::Left
return




;========================;
#IfWinActive ahk_class Valve001 ahk_exe gmod.exe
;========================;

;=== 2W and 3E ===;
;===
;2W
$~w::
    if (GetKeyState("2", "P"))
    {
        KeyWait, w
        KeyWait, 2
        Sleep, 150
        Send, {2 Down}
    }
return 

/*
;Double tap 2
$~2::
if (A_PriorHotKey = "$~2" and A_TimeSincePriorHotkey < 300)
{
    ; Wait for the second press of '2'
    KeyWait, 2
    ; Check if '2' was pressed again quickly
    if (A_TimeSincePriorHotkey < 300)
    {
        Sleep 150
        Send, {2 Down}
    }
}
return
*/
;-

;3E
$~e::
    if (GetKeyState("3", "P"))
    {
        KeyWait, e
        KeyWait, 3
        Sleep, 150
        Send, {3 Down}
    }
return

/*
;Double tap 3
$~3::
if (A_PriorHotKey = "$~3" and A_TimeSincePriorHotkey < 300)
{
    KeyWait, 3
    if (A_TimeSincePriorHotkey < 300)
    {
        Sleep 150
        Send, {3 Down}
    }
}
return
*/



;=== Invisible and Santa Skin Changes ===;						
	;(Use - and = to copy the commands to clipboard to put into console, since it doesnt work as autoexec, likely because it has to be a "perfect match")
;===
;If - is pressed, copy invisible command
-::Clipboard := "playermodel_loadfav ""!DEFAULT - Santa Claus"""
=::Clipboard := "playermodel_loadfav ""-Invisible Playermodel"""















;=== Double Tap F4 to keep Henrys Animation Tool Open ===;
;===
doubleTapFlag := false
f4HeldDown := false

; Function to simulate holding down F4 indefinitely
HoldF4() {
    global f4HeldDown
    f4HeldDown := true
    Send, {F4 Down}
    ; Loop until F4 is released
    While f4HeldDown {
        Sleep, 100
    }
}

; Function to release F4 key
ReleaseF4() {
    global f4HeldDown
    f4HeldDown := false
    Send, {F4 Up}
}

~F4::
    if (doubleTapFlag) {
        doubleTapFlag := false
        
        Sleep, 140		; SET TIME HERE
        
        HoldF4()
    } else {
        doubleTapFlag := true
        SetTimer, ResetDoubleTapFlag, 300
    }
    return

; Reset the double tap flag timer
ResetDoubleTapFlag:
    doubleTapFlag := false
    return

; Define a hotkey to release F4 if it's being held down
F4 Up::
    ; If F4 was being held down, release it
    if (f4HeldDown) {
        ReleaseF4()
    }
    return















;===
;===
;=== EVERYTHING MUST BE ABOVE THIS POINT, BECAUSE OF THE #IF AT THE END!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
;=== NOTHING CAN BE BELOW THIS POINT
;===


;=== Tab-Right Click (If left is held) ===;
;===
capslock::LButton
#If GetKeyState("LButton", "P")
*Tab::RButton
#If		;end if statement


;=== Double Tap LCtrl to hold crouch ===;
;=== //removed because it caused glitches with clipboard history (for some reason) and took a while to figure out this was the cause










;===























/*
;		Commented out because this causes windows clipboard history to just paste a v, for some reason...



;=== Double Tap LCtrl to hold crouch ===;
;===
LCtrl:: 
    If (A_PriorHotkey = A_ThisHotkey && A_TimeSincePriorHotkey < 400) ; If Left Ctrl was pressed twice quickly
    {
        Send {RControl} ; If you ever want to do something with RCtrl, just bind a different key to toggle crouch
        return
    }
    else
    {
        Send {LCtrl down} ; Hold Left Ctrl down
        KeyWait, LCtrl ; Wait for Left Ctrl to be released
        Send {LCtrl up} ; Release Left Ctrl
        return
    }



*/



