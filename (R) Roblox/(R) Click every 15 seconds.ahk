#MaxThreadsPerHotkey 3

^4::
Toggle := !Toggle
Loop
{
	If (!Toggle)
		Break
	Click
	Sleep 15000
}
Return