$LWin::
if LWin_presses > 0
{
	LWin_presses += 1
	SetTimer, KeyLWin, 300
	return
}
LWin_presses = 1
SetTimer, KeyLWin, 300
return

KeyLWin:
SetTimer, KeyLWin, off
if LWin_presses = 1
{
	KeyWait, LWin, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LWin key once sustained
	 else
		;MsgBox, pressed the LWin key once
                Send {LWin}
}
else
if LWin_presses = 2
{
	KeyWait, LWin, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LWin key twice sustained
	 else
		MsgBox, pressed the LWin key twice
}
else
if LWin_presses > 2
{
	KeyWait, LWin, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LWin key three times sustained
	 else
		MsgBox, pressed the LWin key three times
}
LWin_presses = 0
return