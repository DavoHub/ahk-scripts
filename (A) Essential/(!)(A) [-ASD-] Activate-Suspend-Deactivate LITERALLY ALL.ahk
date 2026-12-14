#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
} 



;;; [-A-] Activate LITERALLY ALL - Files in Startup [ ^!+A ];;;     (can change to only be .ahk files)


^!+A::

;deactivate all first
DetectHiddenWindows, On 
WinGet, List, List, ahk_class AutoHotkey 
Loop %List% 
  { 
    WinGet, PID, PID, % "ahk_id " List%A_Index% 
    If ( PID <> DllCall("GetCurrentProcessId") ) 
         PostMessage,0x111,65405,0,, % "ahk_id " List%A_Index% 
  }

sleep 10

;then run all
Loop, Files, C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\*.*
{
Run, "%A_LoopFileLongPath%"
}
return




;;; [-S-] Suspend LITERALLY ALL - Files in Startup [ ^!+S ] ;;;

~^!+S::
DetectHiddenWindows, On 
WinGet, List, List, ahk_class AutoHotkey 
Loop %List% 
  { 
    WinGet, PID, PID, % "ahk_id " List%A_Index% 
    If ( PID <> DllCall("GetCurrentProcessId") ) 
         PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index% 
  }
return




;;; [-D-] Deactivate LITERALLY ALL [ ^!+D ] ;;;

~^!+D::
DetectHiddenWindows, On 
WinGet, List, List, ahk_class AutoHotkey 
Loop %List% 
  { 
    WinGet, PID, PID, % "ahk_id " List%A_Index% 
    If ( PID <> DllCall("GetCurrentProcessId") ) 
         PostMessage,0x111,65405,0,, % "ahk_id " List%A_Index% 
  }

return














;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;This will suspend all your other scripts.
;PostMessage,0x111,65305

;This will exit all your other scripts
;PostMessage,0x111,65405

;This will pause all your other scripts.
;PostMessage,0x111,65403

;This will reload all your other scripts.
;PostMessage,0x111,65400

;This will edit (Open Script in text editor) all your other scripts
;PostMessage,0x111,65401


;There's something similar too here for more reference material. https://github.com/deliciouslysmug/ahk/blob/master/AhkManager.ahk
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;