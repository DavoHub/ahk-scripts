alpha := "abcdefghijklmnopqrstuvwxyz"
Loop % StrLen(alpha) {
  c := SubStr(alpha, A_Index, 1)
  #UseHook on
  Hotkey %c%, Studly
}

Studly:
if GetKeyState("CapsLock", "T")
{
	Count++
	switch Mod(Count,2)
	{
	Case 0 :
		Send, % Format("{:U}", A_ThisHotkey)
	Case 1 :
		Send, % Format("{:L}", A_ThisHotkey)
	}
} else {
count := 0
Send %A_ThisHotkey%
}
return