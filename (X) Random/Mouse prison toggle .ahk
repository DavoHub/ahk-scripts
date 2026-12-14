Coordmode, ToolTip, Screen

Tooltip:
Tooltip,
Return

Toggle:= 0

$^+p::
Toggle := !Toggle

If Toggle = 1
Tooltip, PRISON, 0, 0
Else


#If Toggle = 1

Loop {
Mousemove coordinates 960, 483
}

#If