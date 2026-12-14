+`::                                ; shift`
    KeyWait, ``                     ; wait for ` so it doesn't repeat if this hotkey is held down
    LoopClick(toggle := !toggle)    ; start and stop the function LoopClick
Return

LoopClick(toggle)
{
    static x, y
    if toggle
    {
        InputBox, output,, % "Enter x, y coordinates",,,150  ; Get user input
        coords := StrSplit(output, ",", A_Space)             ; split output into array of coords
        x := coords[1], y := coords[2]                       ; x is first array element, y is second array element
        SetTimer, Timer, 0                                   ; start timer
    }
    else if !toggle
    {
        SetTimer, Timer, off                                 ; if toggle off, stop timer
    }
    
    Timer:
        Click down %x%, %y%    ;one i want to change
        Sleep 150

Mousemove coordinates 198, 370
sleep 100
Click, up

Sleep 100

Send, ^+c

Sleep 2500

click, 801, 336, 2

sleep 500

Send, ^c
sleep 50


Send, ^w
Sleep 500 ;close tab for glitch



Send, ^2
sleep 300

click, 351, 381 ;box

sleep 200
Send ^v
sleep 300
click, 262, 422

;Answer In

sleep 300
click, 1291, 628

sleep 300
click, 799, 476
sleep 300
click, 956, 485
sleep 300
click, 956, 485
sleep 700
click, 961, 490

;WRONG 	WRONG	WRONG	WRONG	WRONG	WRONG	WRONG

sleep 210000    ;minutes

click, 262, 422
sleep 300
click, 262, 422

sleep 300
click, 800, 480

sleep 300
click, 961, 490
sleep 300
click, 961, 490
sleep 700
click, 961, 490


Sleep 210000

return

}

