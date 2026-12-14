SetCapsLockState AlwaysOff

*CapsLock::
  If (A_ThisHotkey=A_PriorHotkey) && (A_TimeSincePriorHotkey<300)
    If GetKeyState("CapsLock","T")
      SetCapsLockState Off
    Else
      SetCapsLockState On
  KeyWait CapsLock
Return