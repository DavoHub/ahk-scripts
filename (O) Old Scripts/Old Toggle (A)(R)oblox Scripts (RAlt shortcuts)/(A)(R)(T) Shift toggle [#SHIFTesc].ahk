#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,Yellow
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return

#+Esc::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return

#If Toggle
LShift::Send % "{Blind}{LShift " (GetKeyState("LShift")?"Up}":"Down}")


#If Toggle
+`::Send ``

#If Toggle
+/::Send {Shift Up}/{Shift Down}
#If