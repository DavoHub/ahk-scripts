#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,Red
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return

;^+q::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
#If Toggle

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

;r::
;Send, {;}
;Sleep 100
;Send, {up}
;Sleep 100
;Send, {enter}
;sleep 100
;return
