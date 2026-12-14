#m::Mute4Window()

Mute4Window(Window=""){
	DetectHiddenWindows On
	if Window = 
		WinGetActiveTitle, Active
	else Active := Window
	Run, %A_WinDir%\System32\SndVol.exe, %A_WinDir%\System32\, Hide
	WinWaitActive, ahk_class #32770,, 3
	WinActivate, ahk_class #32770
	sleep, 500	;not needed but still
	ControlClick, Mute for %Active%
	WinKill, ahk_class #32770
	DetectHiddenWindows Off
}