;~ SetBatchLines -1
message = RUNNING, WAIT PLEASE!
len := StrLen(message)
xMargin := 50
initialYPos := 20
charW := (A_ScreenWidth - 3 * xMargin) / len

Gui +ToolWindow +AlwaysOnTop -SysMenu -Caption
Gui Color, 000000
Gui Font, s48, Courier New
Gui Font, , Andale Mono
Loop Parse, message
{
	xPos := xMargin + charW * A_Index
	Gui Add, Text, vp%A_Index% cLime x%xPos% y%initialYPos%, %A_LoopField%
	xPos%A_Index% := xPos
	yPos%A_Index% := initialYPos
}
Gui +LastFound
WinSet, Transparent, 128
Gui Show, x0 y0 w%A_ScreenWidth% h%A_ScreenHeight%, Splash
SetTimer Animate, 200
Return

GuiEscape:
ExitApp

Animate:
	yMin := 0
	Loop %len%
	{
		Random r, 5, 20
;~ 		Random r, 20, 100	; Much faster, for tests...
		yPos%A_Index% += r
		if (yPos%A_Index% > yMin)
			yMin := yPos
		Gosub MoveControls
	}
	if (yMin > A_ScreenHeight)
	{
		Loop %len%
		{
			yPos%A_Index% := initialYPos
		}
		yMin := 0
		Gosub MoveControls
	}
Return

MoveControls:
	Loop %len%
	{
		xPos := xPos%A_Index%
		yPos := yPos%A_Index%
		GuiControl Move, p%A_Index%, x%xPos% y%yPos%
	}
Return