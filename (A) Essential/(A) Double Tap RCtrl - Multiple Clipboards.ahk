Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, 1AA7EC
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return





;^gui stuff^







CoordMode ToolTip                            ;ToolTip uses screen coords

$~RCtrl up::                                      ;Hotkey
  Taps++                                     ;  Add 1 to Taps
  SetTimer RCtrlClick,-200                    ;  Run tClicks after 200ms (once)
Return                                       ;End code block

#If (Flag=1)     ;If double tap RCtrl
1::Copy(1)
2::Copy(2)
3::Copy(3)
4::Copy(4)
5::Copy(5)
6::Copy(6)
7::Copy(7)
8::Copy(8)
9::Copy(9)
0::Copy(10)
-::Copy(11)
=::Copy(12)



/*
;== move window ==;
up::Send #{up}
left::Send #{left}
right::Send #{right}
down::Send #{down}
*/






#If (Flag=2)        ;If triple tap RCtrl
1::Paste(1)
2::Paste(2)
3::Paste(3)
4::Paste(4)
5::Paste(5)
6::Paste(6)
7::Paste(7)
8::Paste(8)
9::Paste(9)
0::Paste(10)
-::Paste(11)
=::Paste(12)





#If                                          ;Hotkeys below are not affected

RCtrlClick:                                   ;Timer
  If (Taps=2){                               ;  If RCtrl pressed 2x
    If (Flag=1) or (Flag=2)                  ;    And Flag is 1 (copy) or 2 (paste)   ;=============================
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=1                                ;      Turn on copy mode
  }Else If (Taps=3){                         ;  If RCtrl pressed 3x
    If (Flag=2)                              ;    And Flag is 2 (paste)
      Flag:=0                                ;      Turn off
    Else                                     ;    Otherwise
      Flag:=2                                ;      Turn on paste mode
  }                                          ;  End If block


  If (Taps>1){                               ;  If RCtrl pressed more than once
    If (Flag=0) 
	{                           
      ;Mode:="Tab."  
      ;gui,destroy 
      gui,hide 
	}                     
    Else If (Flag=1) 
	{                 
      ;Mode:="Copy."  
      GuiControl ,,Status,% (Double_RCtrl := true)?"1":"Off"
      Gui % "1:" (Double_RCtrl?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
	}                    
    Else If (Flag=2) 
      {
      ;Mode:="Paste."    
      GuiControl ,,Status,% (Triple_RCtrl := true)?"2":"Off"
      Gui % "1:" (Triple_RCtrl?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
       }}



  Taps:=0                                    ;  Reset tap counter
Return                                       ;End code block

TT:                                          ;Timer to turn off ToolTip
  ToolTip                                    ;  Turn off ToolTip
Return















Copy(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^c
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Cut(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^x
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Paste(clipboardID)
{
	global
	local oldClipboard := ClipboardAll ; Save the (real) clipboard

	Clipboard := ClipboardData%clipboardID%
	Send ^v

	Clipboard := oldClipboard ; Restore old (real) clipboard
	oldClipboard = 
}