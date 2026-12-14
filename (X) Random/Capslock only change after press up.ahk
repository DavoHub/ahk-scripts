*CapsLock up:: ; Fire the hotkey even if extra modifiers are being held down. 

{
	If GetKeyState("CapsLock", "T") 
   		SetCapsLockState, off
	else
   		SetCapsLockState, on
}
Return