#Persistent		; do not remove this, if you do script wont work.
    Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)
    

; Set up a variable to keep track of whether GMOD was previously active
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









