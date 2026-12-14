
/*
`::click down
` up::click up
*/

;CoordMode, ToolTip, Screen

;------------------------------------------------
; Clicks recording and playback
;------------------------------------------------
coordmode, pixel, screen
coordmode, tooltip, screen
coordmode, mouse, screen


SetTimer, MoveToolTip, 50

MoveToolTip:
	if !GetKeyState("CapsLock","T")
		tooltip,


#if GetKeyState("CapsLock","T") 

	

tab::tab


` & tab:: ;<-- Reset clicks recorder index
	clickycount = 0 ;<-- restart the locations pointer
	CoordMode ToolTip, Screen   ;THE THING
	tooltip, Clickpoint: %clickycount%, 0, 0
	sleep 1000
	tooltip, 
	Return

tab & `:: ;<-- capture click location
	while (getkeystate("`","p"))
	{
	}
	If (clickycount = 0)
	{	mt0 := A_TickCount
	}
	prevticks := mt%clickycount%
	clickycount++
	MouseGetPos, clickyX%clickycount%,clickyY%clickycount%
	Sleep 100
	clickyT%clickycount% := A_Tickcount
	clickyS%clickycount% := (clickyT%clickycount% - prevticks)
	CoordMode ToolTip, Screen   ;THE THING
	tooltip, Clickpoint: %clickycount%, 0, 0
	;sleep 100
	;tooltip, 
	Return

;....................................
`:: ;<-- run the clicks Replay
	MouseGetPos, clickydefX, clickydefY
	sleep 100
	Loop %clickycount%
	{   locx := clickyX%A_Index%
		locy := clickyY%A_Index%
		sleeptime := clickyS%A_Index%
		;tooltip, clicking %A_Index% %xloc%`,%yloc%,50,30,2
		MouseMove, %locx%, %locy%
		Sleep 100
		click %xloc%, %yloc%
		Sleep, %sleeptime%
	}
	MouseMove, %clickydefX%, %clickydefY%
	tooltip, , , , 2
	;tooltip, Clickpoint: %clickycount%, 0, 0
	;Sleep, 1000
	tooltip, 
	Return




;esc::tooltip,




return
	


