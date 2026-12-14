endKeys := "{BS}{Enter}{Insert}{Home}{Pgup}{PdDwn}End}{Delete}"
. "{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}"
. "{LShift}{RShift}{Tab}{Esc}{CAPSLOCK}{Ctrl}{PrintScreen}{NumLock}"
. "{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}"
. "{Numpad7}{Numpad8}{Numpad9}{NumpadDel}{Up}{Down}{Left}{Right}"


#SingleInstance 
Gui,1:+AlwaysOnTop -Caption +Owner
Gui,1:Font, s12, Arial bold
Gui,1:Color, FFA500
Gui,1:Add, Text, Center vStatus cBlack, Off
Gui,1:Show, AutoSize Center Hide

HideGUI:
Gui,1:Hide
return

;^gui stuff^




~Shift Up::

;==was shift double tapped?
Input, key, V L1 t0.5 E, % endKeys
If (Errorlevel ~= "Shift") {
Double_SHIFT := true


;=gui
toggle := !toggle
GuiControl,, Status, % toggle ? "On" : "On"
Gui,1:Show, % "NoActivate x" . A_ScreenWidth - 85 . "y16",
SetTimer, HideGUI, -1250


;=hold shift
KeyWait, Shift      ; Waits for the Shift key to be released before continuing the script.
Send {Shift down}
Sleep 1250          ;^^dont forget -2000^^
Send {Shift up}


Double_SHIFT := false
}
return


#If (Double_SHIFT)

