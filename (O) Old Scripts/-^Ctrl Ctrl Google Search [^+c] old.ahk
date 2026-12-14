~Ctrl::                  ;Hotkey
  KeyWait Ctrl,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Ctrl,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fCtrl2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Ctrl Up::fCtrl2:=0       ;Reset double-tap flag on release



~Shift::                  ;Hotkey
  KeyWait Shift,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Shift,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fShift2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Shift Up::fShift2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;

;---------------------------------Google search---------------------------------
^+c::
{
 Send, ^c
 Sleep 50
 Run, https://www.google.com/search?q=%clipboard%
 Return
}




#If fCtrl2		          
^+c::
{
 Send, ^c
 sleep 50
 Run, "chrome.exe" -incognito "https://www.google.com/search?q=%clipboard%"
 Return
}





#If


^#c::        ;image search
{
 Send, ^c
 Sleep 50
 Run, https://www.google.com/search?tbm=isch&q=%clipboard%
 Return
}