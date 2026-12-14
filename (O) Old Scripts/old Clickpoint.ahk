tab::tab


;Must be in same script, if not then one doesnt work (possibly since both use tab as a modifier)
;(A) ClickPoint [Tab ` ]
CoordMode Mouse 	;Use screen-wide coords

Tab & `::
MouseGetPos CX,CY 	;Store wanted position

`::
MouseGetPos OX,OY	;Store current position
MouseClick L,CX,CY,,0 	;Click wanted position
MouseMove OX,OY,0 	;Return to previous position
Return




