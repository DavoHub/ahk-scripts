#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}



~Ctrl::                  ;Hotkey
  KeyWait Ctrl,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Ctrl,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fCtrl2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Ctrl Up::fCtrl2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;

;---------------------------------Google search---------------------------------
^+c::Search()  
return


;=========

Search() {
    ;bak := ClipboardAll
    query := Clipboard
    Clipboard := ""
    Send ^c
    ClipWait 0
    if (!ErrorLevel)
        query := Clipboard
    if (!query)
        return
    Run % query ~= "^https?:\/\/" ? query
        : "https://www.google.com/search?q=" StrReplace(query, " ", "%20")
    ;Clipboard := bak
}

return


^!c::        ;image search (^!c)
{
 Send, ^c
 Sleep 50
 Run, "chrome.exe" "https://www.google.com/search?tbm=isch&q=%clipboard%"
 return
}
return





;Incognito

;=========
#If fCtrl2	

^+c::        ;incognito search (^^+c)
{
 Send, ^c
 Sleep 50
 Run, "chrome.exe" -incognito "https://www.google.com/search?q=%clipboard%"
}
return


	          
^!c::		;incognito image search (^^!c)
{
 Send, ^c
 sleep 50
 Run, "chrome.exe" -incognito "https://www.google.com/search?tbm=isch&q=%clipboard%"
 Return
}










#If




;old
/*
   ;Clipboard := "" ; Clear the clipboard
   Send, {CTRLDOWN}c{CTRLUP}
   if (Clipboard = "") {
      ;msgbox you didn't select anything
	Run, "chrome.exe"

   } else {
      ;msgbox you selected >>>%clipboard%<<<
	Search()

   }
return
*/


