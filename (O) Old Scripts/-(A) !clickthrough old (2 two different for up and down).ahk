#InstallKeybdHook

~LWin::                  ;Hotkey
  KeyWait LWin,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait LWin,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fLWin2:=1          ;      Activate double-tap flag
Return                  ;End code block
~LWin Up::fLWin2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;
TurnOffSI:
SplashImage, off
SetTimer, TurnOffSI, 1000, Off

;---------------------------------gmail 2 gmail---------------------------------

#space::
WinGet, currentWindow, ID, A
WinSet, ExStyle, +0x80020, ahk_id %currentWindow%
return



#If fAlt2    		          
#space::
MouseGetPos,,, MouseWin ; Gets the unique ID of the Window under the mouse
WinSet, ExStyle, -0x80020, ahk_id %currentWindow%
return


#If