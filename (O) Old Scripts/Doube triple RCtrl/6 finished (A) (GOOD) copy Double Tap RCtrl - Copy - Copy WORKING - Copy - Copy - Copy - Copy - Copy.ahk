#SingleInstance Force

endKeys := "{BS}{Enter}{Insert}{Home}{Pgup}{PdDwn}End}{Delete}"
. "{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}"
. "{LShift}{RCtrl}{Tab}{Esc}{CAPSLOCK}{Ctrl}{PrintScreen}{NumLock}"
. "{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}"
. "{Numpad7}{Numpad8}{Numpad9}{NumpadDel}{Up}{Down}{Left}{Right}"

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, 1AA7EC
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return





;^gui stuff^




#If !(DOUBLE_CTRL) & !(TRIPLE_CTRL)
1::1

~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        ;DOUBLE_CTRL := true                 ; turn on DOUBLE_CTRL

  	GuiControl ,,Status,% (DOUBLE_CTRL := true)?"1":"Off"
  	Gui % "1:" (DOUBLE_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

; msgbox 1

/*

        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RCtrl")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_CTRL to false
            DOUBLE_CTRL := false
	    TRIPLE_CTRL := false
*/
    }

sleep 100
Return







#If (DOUBLE_CTRL) & !(TRIPLE_CTRL)  ;if double



~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        DOUBLE_CTRL := false
	TRIPLE_CTRL := true
        ;Gui,1:Hide

  	GuiControl ,,Status,% (TRIPLE_CTRL := true)?"2":"Off"
  	Gui % "1:" (TRIPLE_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

;msgbox 2


sleep 500

    }
Return


;code here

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







#If (TRIPLE_CTRL) & !(DOUBLE_CTRL)  ;if triple

Gui, Color, Green

Gui, Submit, NoHide



~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        DOUBLE_CTRL := false
	TRIPLE_CTRL := false                 ; turn on DOUBLE_CTRL
        Gui,1:Hide

;msgbox 3



/*

        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RCtrl")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_CTRL to false
            DOUBLE_CTRL := false
	    TRIPLE_CTRL := false

*/
    }


sleep 500
Return


;code here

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
















#If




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