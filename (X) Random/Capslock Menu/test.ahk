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
        Click %x%, %y%    ;one i want to change
        Sleep 100
        Click 171, 489
        Sleep 400
    Return
}