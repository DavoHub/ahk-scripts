Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, red
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return



;^gui stuff^




;;; you can also do shortcuts and modifiers ;;;




CoordMode ToolTip                            ;ToolTip uses screen coords

$~RAlt up::                                      ;Hotkey
  Taps++                                     ;  Add 1 to Taps
  SetTimer RAltClick,-200                    ;  Run tClicks after 200ms (once)
Return                                       ;End code block



#If (Flag=1)     ;If double tap RAlt


;;;;;;;;;;; Hold Right CLick ;;;;;;;;;;;
r::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(R)(T) Capslock - Right Click Toggle.ahk
        exit      
        Return


;;;;;;;;;;; Hold Shift [LShift] ;;;;;;;;;;;
;^s::
Lshift::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(R)(T) Shift Toggle.ahk
        exit      
        Return


;;;;;;;;;;; Q - Spawn Plank Fling Things ;;;;;;;;;;;
Q::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(R)(T) Q - Spawn Plank (Fling People).ahk
        exit      
        Return


;;;;;;;;;;; Selected Text Copy-Paste ;;;;;;;;;;;
up::
c::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, "(A)(R)(T)\(A)(T) Selected Copy-Paste [RAlt Paste].ahk"
        exit      
        Return


;;;;;;;;;;; MouseMove ;;;;;;;;;;;
capslock::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(T) Capslock Mouse move [WASD].ahk
        exit      
        Return


;;;;;;;;;;; NumPad ;;;;;;;;;;;
N::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(T) Numpad Toggle.ahk
        exit      
        Return


;;;;;;;;;;; Roblox Piano ;;;;;;;;;;;
P::
Gui,1:Hide
Flag=0
DetectHiddenWindows, on

        Run, (A)(R)(T)\(A)(R) Roblox Piano.ahk

        Gui,1:Hide
	Flag=0
        exit
        return



esc::
    Flag=0
    Gui,1:Hide
    exit
    return






1::
Send {F1}
2::
Send {F2}
3::
Send {F3}
4::
Send {F4}
5::
Send {F5}
6::
Send {F6}
7::
Send {F7}
8::
Send {F8}
9::
Send {F9}
0::
Send {F10}
-::
Send {F11}
=::
Send {F12}

    Gui,1:Hide
    Flag=0
    exit
    Return


#If











#If (Flag=2)        ;If triple tap RAlt




;stuff lol








#If                                          ;Hotkeys below are not affected

RAltClick:                                   ;Timer
  If (Taps=2){                               ;  If RAlt pressed 2x
    If (Flag=1) or (Flag=2)                  ;    And Flag is 1 (copy) or 2 (paste)   ;=============================
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=1                                ;      Turn on copy mode
  }Else If (Taps=3){                         ;  If RAlt pressed 3x
    If (Flag=2)                              ;    And Flag is 2 (paste)
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=2                                ;      Turn on paste mode
  }                                          ;  End If block


  If (Taps>1){                               ;  If RAlt pressed more than once
    If (Flag=0) 
	{                           
      ;Mode:="Tab."  
      ;gui,destroy 
      gui,hide 
	}                     
    Else If (Flag=1) 
	{                 
      ;Mode:="Copy."  
      GuiControl ,,Status,% (Double_RAlt := true)?"On":"Off"
      Gui % "1:" (Double_RAlt?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
	}                    
    Else If (Flag=2) 
      {
      ;Mode:="Paste."    
      GuiControl ,,Status,% (Triple_RAlt := true)?"2":"Off"
      Gui % "1:" (Triple_RAlt?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
       }}



  Taps:=0                                    ;  Reset tap counter
Return                                       ;End code block

TT:                                          ;Timer to turn off ToolTip
  ToolTip                                    ;  Turn off ToolTip
Return










