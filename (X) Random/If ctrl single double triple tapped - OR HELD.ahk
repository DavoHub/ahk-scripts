$LCtrl::
if LCtrl_presses > 0
{
	LCtrl_presses += 1
	SetTimer, KeyLCtrl, 300
	return
}
LCtrl_presses = 1
SetTimer, KeyLCtrl, 300
return

KeyLCtrl:
SetTimer, KeyLCtrl, off
if LCtrl_presses = 1
{
	KeyWait, LCtrl, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LCtrl key once sustained
	 else
		MsgBox, pressed the LCtrl key once
}
else
if LCtrl_presses = 2
{
	KeyWait, LCtrl, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LCtrl key twice sustained
	 else
		MsgBox, pressed the LCtrl key twice
}
else
if LCtrl_presses > 2
{
	KeyWait, LCtrl, T0.4
	If (ErrorLevel)
		MsgBox, pressed the LCtrl key three times sustained
	 else
		MsgBox, pressed the LCtrl key three times
}
LCtrl_presses = 0
return