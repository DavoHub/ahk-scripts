;move mouse either by
;holding down capslock 
;or winkey capslock to activate toggle (capslock on to work)

;arrowkeys to move/ space and alt to click


#SingleInstance Force
set_icon()


Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color,White
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide


  GuiControl ,,Status,% (Toggle:=!Toggle)?"On":"Off"
  Gui % "1:" ("Show"),% "NoActivate x" A_ScreenWidth-85 " y16"

Gui,1:Show




#If GetKeyState("CapsLock", "T") ;or GetKeyState("CapsLock", "P")

*Space::Click, Down Left
*Space Up::Click, Up Left
*Alt::Click, Down Right
*Alt Up::Click, Left Right

*Q::Click, Down Left
*Q Up::Click, Up Left
*E::Click, Down Right
*E Up::Click, Left Right


*$A::
*$D::
*$W::
*$S::
    key_move_mouse(A_TickCount)
    KeyWait, % SubStr(A_ThisHotkey, 3)

return


key_move_mouse(time:=0) {
    pixels  := ((A_TickCount - time) > 3000 ? 8 : (A_TickCount - time) > 1500 ? 4 : 2)
    , m     := GetKeyState("Shift", "P") ? 7.5 : 1
    , x     := GetKeyState("A", "P") ? pixels * 1.5 * -1 : GetKeyState("D", "P") ? pixels * 1.5 : 0
    , y     := GetKeyState("W", "P")   ? pixels * -1 : GetKeyState("S", "P")  ? pixels : 0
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







#If


*RAlt::                        ;'*' ignores modifiers
  profile++
  SetTimer check_profile,-300  ;Time (ms) before running 'check_profile' 
Return

check_profile:
  If (profile=2)
    ExitApp
  profile:=0 ; Reset variable
Return


