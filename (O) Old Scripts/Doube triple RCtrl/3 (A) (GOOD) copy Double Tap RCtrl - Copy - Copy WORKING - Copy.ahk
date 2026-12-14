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

Gui 2:Color, Black
Gui 2:Add,Text,Center vStatus c1AA7EC,Off
return


;^gui stuff^




#If !(DOUBLE_CTRL) & !(TRIPLE_CTRL)

~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        ;DOUBLE_CTRL := true                 ; turn on DOUBLE_CTRL

  	GuiControl ,,Status,% (DOUBLE_CTRL := true)?"On":"Off"
  	Gui % "1:" (DOUBLE_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

msgbox 1

/*

        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RCtrl")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_CTRL to false
            DOUBLE_CTRL := false
	    TRIPLE_CTRL := false
*/
    }
Return







#If (DOUBLE_CTRL) & !(TRIPLE_CTRL)  ;if double

Gui 1:Color, Black
Gui 1:Add,Text,Center vStatus c1AA7EC,Off



~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        DOUBLE_CTRL := false
	TRIPLE_CTRL := true
        ;Gui,1:Hide

  	GuiControl ,,Status,% (TRIPLE_CTRL := true)?"On":"Off"
  	Gui % "1:" (TRIPLE_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"

msgbox 2


    }
Return






#If (TRIPLE_CTRL) & !(DOUBLE_CTRL)  ;if triple


~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        DOUBLE_CTRL := false
	TRIPLE_CTRL := false                 ; turn on DOUBLE_CTRL
        Gui,1:Hide

msgbox 3

        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RCtrl")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_CTRL to false
            DOUBLE_CTRL := false
	    TRIPLE_CTRL := false
    }
Return













#If

