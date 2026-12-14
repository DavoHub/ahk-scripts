;no admin (doesnt close specific scripts with admin access)







;;; [-A-] Activate ALL - Files in Startup ;;;

^!A::
Loop, Files, C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp\*.*
{
Run, "%A_LoopFileLongPath%"
}
return





;;; [-S-] Suspend ALL - Files in Startup ;;;

~^!S::
DetectHiddenWindows, On 
WinGet, List, List, ahk_class AutoHotkey 
Loop %List% 
  { 
    WinGet, PID, PID, % "ahk_id " List%A_Index% 
    If ( PID <> DllCall("GetCurrentProcessId") ) 
         PostMessage,0x111,65305,0,, % "ahk_id " List%A_Index% 
  }
return




;;; [-D-] Deactivate ALL [ ^!+D ] ;;;

~^!D::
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