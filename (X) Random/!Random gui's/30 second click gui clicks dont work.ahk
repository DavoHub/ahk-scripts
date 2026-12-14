#MaxThreadsPerHotkey 3


Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,Green
Gui 1:Add,Text,Center vStatus cBlack,On
Gui 1:Show,AutoSize Center Hide
Return


^+4::
Toggle := !Toggle

  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return

Loop
{
	If (!Toggle)
		Break
	Click
	Sleep 30000
}
Return