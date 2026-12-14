Gui, Color, Green
Gui, Add, DropDownList, x62 y60 w190 h80 vdrop gchange, one|two|three|four
Gui, Show, w479 h379, Color Change Test
Return

GuiClose:
ExitApp

change:
Gui, Submit, NoHide
if drop = one
{
	Gui, Color, Red
	Return
}
if drop = two
{
	Gui, Color, Blue
	Return
}
Return