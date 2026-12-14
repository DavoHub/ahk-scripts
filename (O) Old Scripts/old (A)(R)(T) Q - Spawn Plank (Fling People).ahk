#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,purple
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide


  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" ("Show"),% "NoActivate x" A_ScreenWidth-85 " y16"

Gui,1:Show


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

q::
;1::
send, e
sleep 40
click 501, 886
sleep 40
click 501, 886
sleep 100
Send, e
return

tab::
Send, {;}
Sleep 100
Send, {up}
Sleep 100
Send, {enter}
sleep 100
return








*RAlt::                        ;'*' ignores modifiers
  profile++
  SetTimer check_profile,-300  ;Time (ms) before running 'check_profile' 
Return

check_profile:
  If (profile=2)
    ExitApp
  profile:=0 ; Reset variable
Return


#If