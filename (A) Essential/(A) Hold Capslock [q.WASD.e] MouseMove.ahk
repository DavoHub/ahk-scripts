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



#If GetKeyState("CapsLock", "P")
*q::Click, Down Left
*q Up::Click, Up Left
;*SPACE::Click, Down Left
;*SPACE Up::Click, Up Left
;
*E::Click, Down Right
*E Up::Click, Left Right
*ALT::Click, Down Right
*ALT Up::Click, Left Right


*$a::
*$d::
*$w::
*$s::
    key_move_mouse(A_TickCount)
    KeyWait, % SubStr(A_ThisHotkey, 3)
Return

#If

key_move_mouse(time:=0) {
    pixels  := ((A_TickCount - time) > 3000 ? 8 : (A_TickCount - time) > 1500 ? 4 : 2)
    , m     := GetKeyState("Shift", "P") ? 3 : 1
    , x     := GetKeyState("a", "P") ? pixels * 5 * -1 : GetKeyState("d", "P") ? pixels * 5.0 : 0  ;CHANGE 3.0 TO MAKE FASTER OR SLOWER
    , y     := GetKeyState("w", "P")   ? pixels * -5 : GetKeyState("s", "P")  ? pixels : 0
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
