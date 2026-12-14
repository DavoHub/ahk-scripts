~Esc::                  ;Hotkey
  KeyWait Esc,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Esc,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fEsc2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Esc Up::fEsc2:=0       ;Reset double-tap flag on release


;;;;;;;;;;;;;;;;;;;;;;;STUFF HERE;;;;;;;;;;;;;;;;;;;;;;;

;---------------------------------esc esc, (hold down on second click)---------------------------------

return



#If fEsc2    		          
Esc::Send !{F4}
return


#If