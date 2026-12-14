^+space::
toggle:=!toggle
if toggle=1
 {
 WinSet, Transparent, 120, A   ;transparent
 Winset, Alwaysontop, ON, A      ;ontop

 WinGet, currentWindow, ID, A
 WinSet, ExStyle, +0x80020, ahk_id %currentWindow%
 }
else
 {
 WinSet, Transparent, OFF, A
 Winset, Alwaysontop, OFF, A      ;ontop

 MouseGetPos,,, MouseWin          ;Gets the unique ID of the Window under the mouse
 WinSet, ExStyle, -0x80020, ahk_id %currentWindow%
 }
return