#If WinActive("ahk_exe Among Us.exe") & GetKeyState("CapsLock", "T")

;=report=
^r::
MouseGetPos, x, y
click, 1136, 684      
sleep 20
MouseMove, x, y
return


;=chat=;
^c::
MouseGetPos, x, y
click, 1218, 33  ;gameplay chat
sleep 20
click, 1081, 99  ;meeting chat
sleep 150
click, 573, 622  ;start talking
sleep 20
;MouseMove, x, y
return



;=kill=
^q::
MouseGetPos, x, y
click, 1260, 535
sleep 20
MouseMove, x, y


;=vent=
^v::
MouseGetPos, x, y
click, 1006, 667
sleep 20
MouseMove, x, y







;WinActivate, ahk_exe AutoHotkey.exe
;WinWaitActive, ahk_exe AutoHotkey.exe