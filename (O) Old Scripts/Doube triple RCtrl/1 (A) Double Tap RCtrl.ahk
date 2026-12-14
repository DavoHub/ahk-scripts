#SingleInstance Force

endKeys := "{BS}{Enter}{Insert}{Home}{Pgup}{PdDwn}End}{Delete}"
. "{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}"
. "{LShift}{RCtrl}{Tab}{Esc}{CAPSLOCK}{Ctrl}{PrintScreen}{NumLock}"
. "{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}"
. "{Numpad7}{Numpad8}{Numpad9}{NumpadDel}{Up}{Down}{Left}{Right}"

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, 1AA7EC
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return



;^gui stuff^





~RCtrl Up::
    KeyWait RCtrl, D T0.5                    ; wait for Ctrl to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Ctrl was double pressed
        ;DOUBLE_CTRL := true                 ; turn on DOUBLE_CTRL

  	GuiControl ,,Status,% (DOUBLE_CTRL := true)?"On":"Off"
  	Gui % "1:" (DOUBLE_CTRL?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"


        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RCtrl")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_CTRL to false
            DOUBLE_CTRL := false
    }
Return





#If (DOUBLE_CTRL)




;;;;;;;;;;; Hold Right CLick ;;;;;;;;;;;

r::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(R)(T) Capslock - Right Click Toggle.ahk
        exit      
        Return





;;;;;;;;;;; Hold Shift [LShift] ;;;;;;;;;;;
;+s::

Lshift::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(R)(T) Shift Toggle.ahk
        exit      
        Return




;;;;;;;;;;; Q - Spawn Plank Fling Things ;;;;;;;;;;;

Q::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\((A)(R)(T) Q - Spawn Plank (Fling People).ahk
        exit      
        Return






;;;;;;;;;;; Selected Text Copy-Paste ;;;;;;;;;;;

up::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(T) Selected Copy-Paste [RCtrl Paste].ahk
        exit      
        Return






;;;;;;;;;;; MouseMove ;;;;;;;;;;;

capslock::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(T) Capslock Mouse move [WASD].ahk
        exit      
        Return





;;;;;;;;;;; NumPad ;;;;;;;;;;;

N::
Gui,1:Hide
DOUBLE_CTRL := false
DetectHiddenWindows, on
        Run, (A)(R)(T)\(A)(T) Numpad Toggle.ahk
        exit      
        Return








esc::
    DOUBLE_CTRL := false
    Gui,1:Hide
    exit
    return



;===== press RCtrl twice to quit =====
*RCtrl::                        ;'*' ignores modifiers
  profile++
  SetTimer check_profile,-300  ;Time (ms) before running 'check_profile' 
Return

check_profile:
  If (profile=2)    ;if double tapped
    DOUBLE_CTRL := false
    Gui,1:Hide
    DOUBLE_CTRL := false
    exit
  profile:=0 ; Reset variable
Return







1::
Send {F1}
2::
Send {F2}
3::
Send {F3}
4::
Send {F4}
5::
Send {F5}
6::
Send {F6}
7::
Send {F7}
8::
Send {F8}
9::
Send {F9}
0::
Send {F10}
-::
Send {F11}
=::
Send {F12}

    Gui,1:Hide
    DOUBLE_CTRL := false
    exit
    Return






#If

