#SingleInstance Force

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, 1AA7EC
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
return




;^gui stuff^





$RCtrl::                                      ;Hotkey
  Taps++                                     ;  Add 1 to Taps
  SetTimer RCtrlClick,-200                    ;  Run tClicks after 200ms (once)
Return       




#If (Flag=1)
gui, hide
tab::msgbox 1


          
#If (Flag=2)
gui, hide
Tab::msgbox 2                             
#If                   

RCtrlClick:                                   ;Timer
  If (Taps=2){                               ;  If RCtrl pressed 2x
    If (Flag=1)                              ;    And Flag is 1 (copy)
      Flag:=0                               ;      Turn off
    Else                                     ;    Otherwise
      Flag:=1                                ;      Turn on copy mode
      GuiControl ,,Status,% (Flag:=1)?"On":"Off"
      Gui % "1:" (Flag:=1?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

  }Else If (Taps=3){                         ;  If RCtrl pressed 3x
    If (Flag=2)                              ;    And Flag is 2 (paste)
      Flag:=0                                ;      Turn off

    Else                                     ;    Otherwise
      Flag:=2                                ;      Turn on paste mode
  }                                          ;  End If block
  Taps:=0                                    ;  Reset tap counter
Return                                       ;End code block



guiHide1() {
Gui, hide
Flag:=0
msgbox suce
}