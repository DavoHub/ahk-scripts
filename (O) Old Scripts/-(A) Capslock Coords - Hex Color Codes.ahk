#Persistent
CoordMode, ToolTip, Screen
Coordmode, Mouse, Screen


settimer start1, 0   ;"0" to make it update position instantly
return


start1:
if !GetKeyState("capslock","T") ; whether capslock is on or off
 {
 ;tooltip 
 ToolTip,,,,1
 ToolTip,,,,2
 }
 else
 {
MouseGetPos X, Y 
PixelGetColor Color, X, Y, RGB

Tooltip, %X% %Y%, 0,0 ,1
ToolTip, %Color%, 0,28 ,2


return


!z::
clipboard =%X%, %Y%
return


!x::
clipboard =%Color%
return

/*
^!x::
clipboard =%RGB color%
return
*/

}