#NoEnv
#Warn
#SingleInstance,Force
SetBatchLines, -1
CoordMode, Mouse, Relative
return

; Shift+F1 starts/stops spamming
*+F1::start_clicking(1)

; Alt+Shift+Right mouse -> Add a point to the list (no limit)
!+RButton::set_points(1)

; Alt+Shift+Ctrl+Right click -> Clear all saved points
^!+RButton::set_points(2)

; === Functions ===
; Manages all your points
set_points(set:=0)
{
    Static points := []                                             ; Permanent array that stores points
    If (set = 2)                                                    ; If set var is 2...
        points := []                                                ; ...erase points 
    Else If (set = 1)                                               ; If set var is 1
    {
        MouseGetPos, x, y                                           ; Get current xy coords
        points.Push({"x":x, "y":y})                                 ; Add to array
    }
    Return points                                                   ; Always return pointer to array
}

; Manages the autoclicking
start_clicking(flop:=0)
{
    Static toggle := 0                                              ; Var to track if autoclick is active
    (flop ? toggle := !toggle : "")                                 ; If flop is true, toggle the toggle var
    If !toggle                                                      ; If toggle is off...
        Return                                                      ; ...do nothing
    points := set_points()                                          ; If toggle is on, get a reference to the points object
    Random, index, % points.MinIndex(), % points.MaxIndex()         ; Randomly choose an index using point's min and max
    ControlClick, % "x" points[index].x " y" points[index].y        ; Then click using that point's x & y vals
    SetTimer, % A_ThisFunc, -50                                     ; Set a timer to run this again in 50 ms
}