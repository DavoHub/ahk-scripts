~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;

;---------------------------------gmail 2 tempmail---------------------------------
!y::
Run, "chrome.exe" "https://www.youtube.com"
return



#If fAlt2    		          
!y::
Run "chrome.exe" -incognito "https://www.youtube.com"
return


#If