#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,a933dc                      ;;;Gui,1:Color, 9CC3F5;;;
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return

^Esc::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return



#If Toggle
0::/
u::4
i::5
o::6
p::*
j::1
k::2
l::3
`;::-
m::0
/::+

Return

#If