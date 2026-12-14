^LWin:: ;Ctrl + left Win key
If Transparent := !Transparent
{
	WinSet, Transparent, 0, ahk_class Shell_TrayWnd
	SoundBeep, 600, 20
}
Else
{
	WinSet, Transparent, 255, ahk_class Shell_TrayWnd
	WinSet, TransColor, OFF, ahk_class Shell_TrayWnd
	WinSet, Transparent, OFF, ahk_class Shell_TrayWnd
	WinSet, Redraw,, ahk_class Shell_TrayWnd
	SoundBeep, 4000, 20
}
Return