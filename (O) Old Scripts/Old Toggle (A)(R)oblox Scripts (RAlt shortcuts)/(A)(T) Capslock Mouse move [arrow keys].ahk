;move mouse either by
;holding down capslock 
;or winkey capslock to activate toggle (capslock on to work)

;arrowkeys to move/ space and alt to click


#SingleInstance Force
set_icon()
Return

~*CapsLock::set_icon()


Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,White
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return


#capslock::
  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" (Toggle?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"
Return

#If GetKeyState("CapsLock", "T") && toggle or GetKeyState("CapsLock", "P")
*Space::Click, Down Left
*Space Up::Click, Up Left
*Alt::Click, Down Right
*Alt Up::Click, Left Right

*$Left::
*$Right::
*$Up::
*$Down::
    key_move_mouse(A_TickCount)
    KeyWait, % SubStr(A_ThisHotkey, 3)
Return

#If

key_move_mouse(time:=0) {
    pixels  := ((A_TickCount - time) > 3000 ? 8 : (A_TickCount - time) > 1500 ? 4 : 2)
    , m     := GetKeyState("Shift", "P") ? 1.5 : 1
    , x     := GetKeyState("left", "P") ? pixels * 1.5 * -1 : GetKeyState("right", "P") ? pixels * 1.5 : 0
    , y     := GetKeyState("up", "P")   ? pixels * -1 : GetKeyState("down", "P")  ? pixels : 0
    MouseMove, % x*m, % y*m, 0 , R
    If (x = 0 && y = 0)
        Return
    bf := Func("key_move_mouse").bind(time)
    SetTimer, % bf, -1
}


set_icon() {
    Menu, Tray, Icon, % A_AhkPath, % (GetKeyState("CapsLock", "T") ? 1 : 4)
    Return
}