	;volume mute
F1::volume_mute

	;volume down
F2::volume_down
return

	;volume up
F3::volume_up

	;mute mic
;F4::

	;brightness down
F5::brightness_down
return

	;brightness up
F6::brightness_up
return

	;change multiple displays layout
;F7::

	;airplane mode
;F8::ms-settings:network-airplanemode
return

	;settings
F9::#i
return

	;camera on/off toggle 
F10::
#NoEnv
#Warn
#SingleInstance, Force
SendMode Input
SetWorkingDir %A_ScriptDir%
#NoTrayIcon

; WINDOWS KEY + Y

#y::
Run, ms-settings:privacy-webcam,, Hide, PIDS
WinWaitActive, Ahk_Pid %PIDS%,, 2,,
SendEvent, {Tab 15}{Space}
Sleep, 500
WinKill, A

Return

	;lock/unlock trackpad mouse movement
F11::~scrolllock::
GetKeystate, scrollstate, scrolllock, T
blockinput, % ((scrollState = "D") ? ("mousemove") : ("mousemoveoff"))
return	

	;printscreen
;F12::PrintScreen