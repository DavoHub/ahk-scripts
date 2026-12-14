~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;---------------------------------translate es>en 2 en>es---------------------------------
;auto to en
!t::

Sleep 15
^c
^c
^c
Send, ^c
Send, ^c
Send, ^c
Sleep 100

;Run, https://translate.google.com/?sl=es&tl=en&text=%clipboard%&op=translate
Run, https://translate.google.com/?sl=auto&tl=en&text=%clipboard%&op=translate
return


#If fAlt2
;en to es
!t::

Sleep 50
Send, ^c
Sleep 100
Send, ^c
Sleep 50

Run, https://translate.google.com/?sl=en&tl=es&text=%clipboard%&op=translate
return





/*
#If
;en to es
^!t::

Sleep 50
Send, ^c
Sleep 100
Send, ^c
Sleep 50

Run, https://translate.google.com/?sl=en&tl=es&text=%clipboard%&op=translate
return








;-translate
!+t::

Sleep 15
^c
^&c
^c
Send, ^c
Send, ^c
Send, ^c
Sleep 50

    Send, ^w
    sleep 50
    Run, https://translate.google.com/?sl=es&tl=en&text=%clipboard%&op=translate
return
*/