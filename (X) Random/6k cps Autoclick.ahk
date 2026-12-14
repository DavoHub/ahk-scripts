ListLines Off
#KeyHistory 0
#NoEnv
SetBatchLines, -1
SetMousedelay -1
Sendmode Input
toggle := 0
Return

F2 up::
	toggle := !toggle
	if toggle
		SetTimer, Clicker, -0
	else
		Reload
	return
	
Clicker:
	loop
	    click
	return