~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;

~Shift::                  ;Hotkey
  KeyWait Shift,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Shift,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fShift2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Shift Up::fShift2:=0       ;Reset double-tap flag on release

;

~Ctrl::                  ;Hotkey
  KeyWait Ctrl,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Ctrl,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fCtrl2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Ctrl Up::fShift2:=0       ;Reset double-tap flag on release