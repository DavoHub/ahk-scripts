~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;---------------------------------Moodle Thingy -2---------------------------------
!m::
Run, https://temp-mail.org/en/
return

;Run, https://schoolmoodle.com/schoolmoodle/enrol/index.php?id=2#section-1



;#If fAlt2    		          
;!m::
;Run, https://temp-mail.org/en/
;return



;shift close moodle thing
!+m::
    Send, ^w
    sleep 50
    Run, https://temp-mail.org/en/
return