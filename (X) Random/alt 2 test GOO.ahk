~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

!g::MsgBox % "Gmail"    ;Normal hotkey action

#If fAlt2               ;These activate on double-tap
!g::MsgBox % "TempMail" ;Alt x2 hotkey action
;...add other double-tap hotkeys here
#If