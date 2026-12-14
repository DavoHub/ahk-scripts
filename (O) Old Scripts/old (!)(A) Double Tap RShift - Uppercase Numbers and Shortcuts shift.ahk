#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}





endKeys := "{BS}{Enter}{Insert}{Home}{Pgup}{PdDwn}End}{Delete}"
. "{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}"
. "{LShift}{RShift}{Tab}{Esc}{CAPSLOCK}{Ctrl}{PrintScreen}{NumLock}"
. "{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}"
. "{Numpad7}{Numpad8}{Numpad9}{NumpadDel}{Up}{Down}{Left}{Right}"

Gui 1:+AlwaysOnTop -Caption +Owner
Gui 1:Font,s12,Arial bold
Gui 1:Color, FFA500
Gui 1:Add,Text,Center vStatus cBlack,Off
Gui 1:Show,AutoSize Center Hide
Return

;^gui stuff^





~RShift Up::
    KeyWait RShift, D T0.5                    ; wait for shift to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Shift was double pressed
        ;DOUBLE_SHIFT := true                 ; turn on DOUBLE_SHIFT

  	GuiControl ,,Status,% (DOUBLE_SHIFT := true)?"On":"Off"
  	Gui % "1:" (DOUBLE_SHIFT?"Show":"Hide"),% "NoActivate x" A_ScreenWidth-85 " y16"


        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "RShift")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_SHIFT to false
            DOUBLE_SHIFT := false
    }
Return





#If (DOUBLE_SHIFT)


;;;;;;;;;;; Edge ;;;;;;;;;;;
e:: 
Run microsoft-edge:
Double_SHIFT := false
Gui,1:Hide
exit
return


;;;;;;;;;;; Opera ;;;;;;;;;;;
o:: 
Send, #2
Double_SHIFT := false
Gui,1:Hide
exit
return

;;;;;;;;;;; Brave ;;;;;;;;;;;
b:: 
Run, "C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe"
Double_SHIFT := false
Gui,1:Hide
exit
return

;;;;;;;;;;; PIANO TIME ;;;;;;;;;;;
p:: 
Run, "-Ahk Apps-\PIANO TIME.ahk"
Double_SHIFT := false
Gui,1:Hide
exit
return




s:: 
MsgBox, Test s
Double_SHIFT := false
Gui,1:Hide
exit
return

f:: 
MsgBox, Test f
Double_SHIFT := false
Gui,1:Hide
exit
return


esc::
    DOUBLE_SHIFT := false
    Gui,1:Hide
    exit
    return


;===== press RShift twice to quit =====
*RShift::                        ;'*' ignores modifiers
  profile++
  SetTimer check_profile,-300  ;Time (ms) before running 'check_profile' 
Return

check_profile:
  If (profile=2)    ;if double tapped
    DOUBLE_SHIFT := false
    Gui,1:Hide
    DOUBLE_SHIFT := false
    exit
  profile:=0 ; Reset variable
Return











`::
1::
2::
3::
4::
5::
6::
7::
8::
9::
0::
-::
=::
[::
]::
\::
`;::
'::
,::
.::
/::
    Send % "+{" A_ThisHotkey "}"     ; send the shift version of the hotkey
    DOUBLE_SHIFT := false
    Gui,1:Hide
Return

#If

