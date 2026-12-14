;Script by footballmonkeey
;Modified by Coolykoen
/*
Shutdowmvar = duration of GUI in seconds
CSpeedVar = how fast colors change; low value=changing rapidly
CChange = how much change there is in color values
CStrength = how light or dark the colors are; lower value=darker colors
*/

#NoEnv
#SingleInstance force
;==============	Variables =================
Shutdowmvar	:= -1		; Default is 20 (-1 to disable)
CSpeedVar	:= 100		; Default is 100
CChange		:= 105		; Default is 105
CStrength	:= 150		; Default is 150 (max 255)

;==============	Static Variables ==========
GUIheight	:= 2160 ;; Default is A_ScreenHeight
GUIwidth	:= 3840  ;; Default is A_ScreenWidth
CMin := CStrength - CChange
CMax := CStrength + CChange
ColorArray	:= [ CSpeedVar, 0, CSpeedVar]		; Color Red, Color Blue, Color Green
Loop % ColorArray.MaxIndex() {
	ArrayCount += 1
	GoSub, CalcFunc
}
ArrayCount := 1

;==============	Timers ====================
SetTimer, ColorProgress, 20
SetTimer, ShutdownProgress, 1000

;==============	Gui =======================
Gui, 1: -DPIscale +ToolWindow -Caption +AlwaysOnTop
Gui, 1: Show, x0 y0 w%GUIwidth% h%GUIheight%, MainChangingColorGui

;==============	Progresses ================
ColorProgress:
	ColorArray[ArrayCount] ++
	GoSub, CalcFunc
	If (Sin%ArrayCount% = CMin || Sin%ArrayCount% = CMax)
		ArrayCount ++
	If (ArrayCount = 4)
		ArrayCount := 1
	Gui, 1: Color, %Hex2%%Hex1%%Hex3%
	
	
Esc::Shutdowmvar = 0
Return

ShutdownProgress:
	if Shutdowmvar = -1
	{
		Return
	}
	Shutdowmvar -= 1
	IfLess Shutdowmvar, 1
	{
		Gui, 1: Destroy
		SetTimer, ColorProgress, OFF
		SetTimer, ShutdownProgress, OFF
		ExitApp
	}
Return

;==============	GoSub ==================
CalcFunc:
Sin%ArrayCount% := CChange*Sin(3.14159265359*(ColorArray[ArrayCount]-(CSpeedVar/2))/CSpeedVar)+CStrength
Hex%ArrayCount% := SubStr( "0" HexBase(Round(Sin%ArrayCount%)), -1 )
Return

HexBase(n) {	; n >= 0, 1 < 16 <= 36 | function by Laszlo | https://autohotkey.com/board/topic/15951-base-10-to-base-36-conversion/
	Loop {
		d := mod(n,16), n //= 16
		m := (d < 10 ? d : Chr(d+55)) . m
		IfLess n,1, Break
	}
	Return m
	}