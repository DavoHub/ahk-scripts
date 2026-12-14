#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, FF7F7F
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide


HideGUI:
Gui,1:Hide




;!+CapsLock::
;  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
;  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
;Return


#If GetKeyState("CapsLock", "T") ;&& toggle
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

*CapsLock::toggle_rbutton()

toggle_rbutton() {
    If !GetKeyState("RButton")
       Click, Right Down
    Else Click, Right Up
}







#If


*RAlt::                        ;'*' ignores modifiers
  profile++
  SetTimer check_profile,-300  ;Time (ms) before running 'check_profile' 
Return

check_profile:
  If (profile=2)
    ExitApp
  profile:=0 ; Reset variable
Return


