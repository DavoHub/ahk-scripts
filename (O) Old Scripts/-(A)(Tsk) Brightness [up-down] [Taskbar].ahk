;------------------------------------------------------------------------------
; Settings
;------------------------------------------------------------------------------
#NoEnv ; For security, performance and compatibility
#SingleInstance force
SendMode Input ; Recommended for better speed and reliability
#MaxHotkeysPerInterval 99999


;;;; HERE ;;;;

#If MouseIsOver("ahk_class Shell_TrayWnd")
Up::Brightness(+9)
Down::Brightness(-9)

.::Brightness(+9)
,::Brightness(-9)

;;;;;;;;;;;;;;

MouseIsOver(WinTitle) {
    MouseGetPos,,, Win
    return WinExist(WinTitle . " ahk_id " . Win)
}


#If



; Version: 2022.07.01.1
; Usage and examples: https://redd.it/owgn3j

Brightness(Offset)
{
	static brightness, wmi := false, last := -1

	if (!wmi) {
		wmi := ComObjGet("winmgmts:\\.\root\WMI")
		query := "SELECT * FROM WmiMonitorBrightness"
		brightness := wmi.ExecQuery(query).ItemIndex(0).CurrentBrightness
	}
	DetectHiddenWindows On
	hWnd := DllCall("User32\FindWindow", "Str","NativeHWNDHost", "Ptr",0)
	PostMessage 0xC028, 0x037,,, % "ahk_id" hWnd
	brightness += Offset
	brightness := Min(100, Max(0, brightness))
	if (brightness = last)
		return
	last := brightness
	query := "SELECT * FROM WmiMonitorBrightnessMethods"
	wmi.ExecQuery(query).ItemIndex(0).WmiSetBrightness(0, brightness)
}
return





; Version: 2021.12.15.1
; Usage and examples: https://redd.it/owgn3j

Volume(Offset)
{
	hWnd := DllCall("User32\FindWindow", "Str","NativeHWNDHost", "Ptr",0)
	DetectHiddenWindows On
	PostMessage 0xC028, 0x0C, 0xA0000,, % "ahk_id" hWnd
	SoundSet % Format("{:+d}", Offset)
	; Sleep 25 ; For smoother change
}
return