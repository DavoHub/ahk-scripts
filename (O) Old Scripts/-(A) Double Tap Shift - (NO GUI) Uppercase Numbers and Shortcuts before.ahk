endKeys := "{BS}{Enter}{Insert}{Home}{Pgup}{PdDwn}End}{Delete}"
. "{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}"
. "{LShift}{RShift}{Tab}{Esc}{CAPSLOCK}{Ctrl}{PrintScreen}{NumLock}"
. "{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}{Numpad0}"
. "{Numpad7}{Numpad8}{Numpad9}{NumpadDel}{Up}{Down}{Left}{Right}"

~Shift Up::
    KeyWait Shift, D T0.5                    ; wait for shift to be pressed again with 0.5 second timeout
    if !ErrorLevel {                         ; Shift was double pressed
        DOUBLE_SHIFT := true                 ; turn on DOUBLE_SHIFT
        Input, key, V L1 T1 E, % endkeys     ; wait for keys
        If (Errorlevel ~= "Shift")           ; any type of errorlevel (e.g. Max, Timeout, Endkey) sets DOUBLE_SHIFT to false
            DOUBLE_SHIFT := false
    }
Return

#If (DOUBLE_SHIFT)


;edge
e:: 
Run microsoft-edge:
Double_SHIFT := false
exit
return


s:: 
MsgBox, Test s
Double_SHIFT := false
exit
return

f:: 
MsgBox, Test f
Double_SHIFT := false
exit
return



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
Return

#If