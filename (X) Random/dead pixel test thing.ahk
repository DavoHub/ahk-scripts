#NoEnv

^1::
	IfWinNotExist, Deadpixel
		{
		Gui, Deadpixel: New, +AlwaysOnTop +ToolWindow -Caption +E0x20
		Gui Color, FFFFFF
		Gui Show, NoActivate xCenter y720 w3 h3, Deadpixel
		WinSet Transparent, 100, Deadpixel
		}
	Else
		{ 
		Gui, Deadpixel: Destroy 
		}	
Return