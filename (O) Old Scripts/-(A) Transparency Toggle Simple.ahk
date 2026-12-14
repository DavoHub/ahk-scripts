^+space::
toggle:=!toggle
if toggle=1
 {
 WinSet, Transparent, 150, A   ;transparent
 Winset, Alwaysontop, , A      ;ontop
 }
else
 {
 WinSet, Transparent, OFF, A	  ;transparent
 Winset, Alwaysontop, OFF, A      ;ontop
 }
return