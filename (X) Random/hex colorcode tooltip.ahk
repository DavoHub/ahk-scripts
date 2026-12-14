#Persistent
CoordMode, ToolTip, Screen


settimer start1, 0 ; "0" to make it update position instantly
return


start1:
if !GetKeyState("capslock","T") ; whether capslock is on or off
 {
 tooltip 
 }
 else
 { 

WatchCursor:
MouseGetPos X, Y 
PixelGetColor Color, %X%, %Y%, RGB
ToolTip, %Color%, 0,28



!x::
clipboard =%Color%
return
}