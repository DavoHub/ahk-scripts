~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;---------------------------------Thesarus !e---------------------------------
!e::

Sleep 15
^c
^&c
^c
Send, ^c
Send, ^c
Send, ^c
Sleep 50

Run, https://www.thesaurus.com/browse/%clipboard%
return



;-shift close thes
!+e::
Sleep 15
Send, ^w

Sleep 15
^c
^&c
^c
Send, ^c
Send, ^c
Send, ^c
Sleep 50

Run, https://www.thesaurus.com/browse/%clipboard%
return