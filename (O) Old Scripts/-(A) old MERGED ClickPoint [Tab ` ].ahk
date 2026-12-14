;(A) Click Point [Tab ` ]
CoordMode Mouse 	;Use screen-wide coords

Tab::Tab
return

Tab & `::
MouseGetPos CX,CY 	;Store wanted position

`::
MouseGetPos OX,OY	;Store current position
MouseClick L,CX,CY,,0 	;Click wanted position
MouseMove OX,OY,0 	;Return to previous position
Return


