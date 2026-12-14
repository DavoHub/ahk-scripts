~Alt::                  ;Hotkey
  KeyWait Alt,T.2       ;  Hold duration check (200ms)
  If !ErrorLevel        ;  Key NOT held (tapped)
    KeyWait Alt,D T.2   ;    2nd press duration check
    If !ErrorLevel      ;    Second tap?
      fAlt2:=1          ;      Activate double-tap flag
Return                  ;End code block
~Alt Up::fAlt2:=0       ;Reset double-tap flag on release

;---------------------------------roblox 2 avatar characters---------------------------------
!r::
Run, https://web.roblox.com/home
return

;-roblox shift
!+r::
    Send, ^w
    sleep 50
    Run, https://web.roblox.com/home
return



#If fAlt2
!r::
Run, www.roblox.com/my/avatar
return

#If



;roblox ctrl shift - provacy join settings
^+r::
Run, https://web.roblox.com/my/account#!/privacy
return