if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
		Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
			ExitApp
			} 

#IfWinActive ahk_class Valve001 ; if Garry's Mod is active


;========================;
;===				  ===;
;=== GMOD-AHK SCRIPTS ===;
;===				  ===;
;========================;


;=== 2W and 3E ===;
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
capslock::LButton
#If GetKeyState("LButton", "P")
*Tab::RButton
#If		;end if statement




;=== Double Tap LCtrl to hold crouch ===;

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



; y::msgbox test










;=== Double Tap F4 to keep Henrys Animation Tool Open ===;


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














