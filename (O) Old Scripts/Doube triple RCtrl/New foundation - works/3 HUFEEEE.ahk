Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, 1AA7EC
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return





;^gui stuff^







CoordMode ToolTip                            ;ToolTip uses screen coords

$Ctrl::                                      ;Hotkey
  Taps++                                     ;  Add 1 to Taps
  SetTimer CtrlClick,-200                    ;  Run tClicks after 200ms (once)
Return                                       ;End code block

#If (Flag=1)                                 ;Hotkeys below this take effect when this is True
Tab::Send ^c                                 ;Copy
#If (Flag=2)                                 ;Hotkeys below this take effect when this is True
Tab::Send ^v                                 ;Paste
#If                                          ;Hotkeys below are not affected

CtrlClick:                                   ;Timer
  If (Taps=2){                               ;  If Ctrl pressed 2x
    If (Flag=1)                              ;    And Flag is 1 (copy)
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=1                                ;      Turn on copy mode
  }Else If (Taps=3){                         ;  If Ctrl pressed 3x
    If (Flag=2)                              ;    And Flag is 2 (paste)
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=2                                ;      Turn on paste mode
  }                                          ;  End If block


  If (Taps>1){                               ;  If Ctrl pressed more than once
    If (Flag=0) 
	{                           
      Mode:="Tab."  
      ;gui,destroy 
      gui,hide 
	}                     
    Else If (Flag=1) 
	{                 
      Mode:="Copy."  
      GuiControl ,,Status,% (Double_CTRL := true)?"1":"Off"
      Gui % "1:" (double_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
	}                    
    Else                                     ;    Otherwise
      Mode:="Paste."                         ;      Assign Mode as "Paste."
    ToolTip % "Tab: " Mode,0,A_ScreenHeight  ;    Display which mode we're using
    SetTimer TT,-500                         ;    Run TT in 500ms to turn off ToolTip
  }                                          ;  End If block
  Taps:=0                                    ;  Reset tap counter
Return                                       ;End code block

TT:                                          ;Timer to turn off ToolTip
  ToolTip                                    ;  Turn off ToolTip
Return