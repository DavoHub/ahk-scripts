toggle := 0

return ; End of auto-execute

~LButton::
    KeyWait LButton, T0.001
    if ErrorLevel
        while toggle && GetKeyState("LButton", "P")
        {
            Click
            Sleep T0.01
        }
return

F3::toggle ^= 1