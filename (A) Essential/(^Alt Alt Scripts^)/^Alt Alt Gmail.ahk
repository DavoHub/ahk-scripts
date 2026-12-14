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
!g::
Run, https://mail.google.com/mail/u/?authuser=email@gmail.com
return

;Run, https://mail.google.com/mail/u/0/#inbox    ;Normal hotkey action



#If fAlt2    		          
!g::
Run, https://mail.google.com/mail/u/?authuser=email@school.edu
return


#If


;-gmail
!+g::
    Send, ^w
    sleep 50
    Run, https://mail.google.com/mail/u/?authuser=email@school.edu
return