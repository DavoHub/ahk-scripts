#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,Red
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return

HideGUI:
Gui,1:Hide
return



!+CapsLock::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return


#If GetKeyState("CapsLock", "T") && toggle


*CapsLock::toggle_rbutton()

toggle_rbutton() {
    If !GetKeyState("RButton")
       Click, Right Down
    Else Click, Right Up
}



;Send % "{Blind}{LShift " . (GetKeyState("LShift") ? "Up}" : "Down}")