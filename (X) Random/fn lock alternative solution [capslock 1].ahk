#SingleInstance
Return

*CapsLock::caps_control()

#If GetKeyState("CapsLock", "P")
*1::F1
*2::F2
*3::F3
*4::F4
*5::F5
*6::F6
*7::F7
*8::F8
*9::F9
*0::F10
*-::F11
*=::F12
#If

caps_control() {
    Static toggle := 0
    If GetKeyState("Shift", "P")
        toggle := !toggle
    SetCapsLockState, % toggle
}