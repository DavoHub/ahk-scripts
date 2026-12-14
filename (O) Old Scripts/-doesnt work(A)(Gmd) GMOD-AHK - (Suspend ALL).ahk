;=== make icon red ===;
;===
#Persistent		; do not remove this, if you do script wont work.
    Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)
    

    

;=== Suspend ALL on Gmod Active ===;
;===
GMODActive := false

; Check GMOD's activity state
CheckGMODActivity:
IfWinActive ahk_class Valve001 ahk_exe hl2.exe
{
    ; If GMOD is now active and wasn't previously, execute the code
    if (!GMODActive) {
        GMODActive := true
        ExecuteCode()
    }
}
else
{
    ; If GMOD is not active and was previously, reset the state and execute the code
    if (GMODActive) {
        GMODActive := false
        ExecuteCode()
    }
}

; Function to execute the code
ExecuteCode() {
    DetectHiddenWindows, On 
    WinGet, List, List, ahk_class AutoHotkey 
    Loop %List% 
    { 
        WinGet, PID, PID, % "ahk_id " List%A_Index% 
        If ( PID <> DllCall("GetCurrentProcessId") ) 
            PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index% 
    }
}

; Check GMOD's activity every 1 second
SetTimer, CheckGMODActivity, 1000



;========================;
#IfWinActive ahk_class Valve001 ahk_exe hl2.exe
;========================;
;===				  ===;
;=== GMOD-AHK SCRIPTS ===;
;===				  ===;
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




;=== Tab-Right Click (If left is held) ===;
;===
capslock::LButton
#If GetKeyState("LButton", "P")
*Tab::RButton
#If		;end if statement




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







