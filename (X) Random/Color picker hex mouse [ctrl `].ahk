Gui, -Caption +ToolWindow +LastFound +AlwaysOnTop +Border
Gui, Font, s12 cBlack ;Set font size & color
Gui, Add, Text, x5 y5 w75 center vupdatetxt, FFFFFF

;Get Color under mouse
^`:: ; Set the shortcut to be used in displaying color under mouse.
MouseGetPos X, Y
PixelGetColor Color, X, Y, RGB
StringRight, color, color, 6

Gui, Color, %color%
CoordMode, Mouse, Screen
MouseGetPos, mx, my
mx:=mx-90
my:=my-40
Gui, -Caption +ToolWindow +LastFound +AlwaysOnTop +Border
Gui, Show, NoActivate x%mX% y%mY% w85 h30
gui, default
guicontrol,, updatetxt, %color%

SetTimer, killgui, 500
clipboard = %color%
return

killgui: ;used for color picker
    gui, hide
	;display popup notifying that value went to clipboard
	ToolTip, `"%clipboard%`" Copied to Clipboard
	SetTimer, RemoveToolTip, 500
    SetTimer, killgui, Off
return

RemoveToolTip:
SetTimer, RemoveToolTip, Off
ToolTip
return