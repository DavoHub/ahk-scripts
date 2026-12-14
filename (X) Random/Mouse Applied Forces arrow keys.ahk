#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
#SingleInstance,Force
	
/*
Purpose: 
Tap the arrow keys to move the mouse cursor.
	
Directions:
** Additional taps of the same direction will increase the speed.
** To stop movement tap any other direction once.
** Press escape to exit.
*/
	
/*
https://www.autohotkey.com/docs/Variables.htm#TickCount
	
A_TickCount
The number of milliseconds that have elapsed since the system was started,
up to 49.7 days. By storing A_TickCount in a variable, elapsed time can later
be measured by subtracting that variable from the latest A_TickCount value. 
For example:
	
StartTime := A_TickCount
Sleep, 1000
ElapsedTime := A_TickCount - StartTime
MsgBox,  %ElapsedTime% milliseconds have elapsed.
*/

left_MovePermission := "no"
right_MovePermission := "no"
up_MovePermission := "no"
down_MovePermission := "no"
any_MovePermission := "no"
xValue = 0
yValue = 0

; As soon as this script starts get the current tick count value.
startTime := A_TickCount

;Create a timer that will run a subroutine called 'updater' every '10' milliseconds.
SetTimer, updater, 10

; Constantly keep Elapsed time updated by subtracting the start time tick count from the current tick count.
While (2>1)
{
elapsedTime := A_TickCount - startTime
}
; Script kill switch
Escape:: ExitApp

; Do this for every time the user presses the "left key".
Left::
if (left_MovePermission == "no")
{
xValue = 0
yValue = 0
any_MovePermission := "no"
left_MovePermission := "yes"
right_MovePermission := "no"
up_MovePermission := "no"
down_MovePermission := "no"
return
}
else
any_MovePermission := "yes"
left_MovePermission := "yes"
xValue += -1
yValue = 0
return

; Do this for every time the user presses the "right key".
Right::
if (right_MovePermission == "no")
{
xValue = 0
yValue = 0
any_MovePermission := "no"
left_MovePermission := "no"
right_MovePermission := "yes"
up_MovePermission := "no"
down_MovePermission := "no"
return
}
else
any_MovePermission := "yes"
right_MovePermission := "yes"
xValue += 1
yValue = 0
return

; Do this for every time the user presses the "up key".
Up::
if (up_MovePermission == "no")
{
xValue = 0
yValue = 0
any_MovePermission := "no"
left_MovePermission := "no"
right_MovePermission := "no"
up_MovePermission := "yes"
down_MovePermission := "no"
return
}
else
any_MovePermission := "yes"
up_MovePermission := "yes"
xValue = 0
yValue += -1
return

; Do this for every time the user presses the "down key".
Down::
if (down_MovePermission == "no")
{
xValue = 0
yValue = 0
any_MovePermission := "no"
left_MovePermission := "no"
right_MovePermission := "no"
up_MovePermission := "no"
down_MovePermission := "yes"
return
}
else
any_MovePermission := "yes"
down_MovePermission := "yes"
xValue = 0
yValue += 1
return

updater:
if (any_MovePermission == "yes" && elapsedTime >= myDelay) 
{
SendMouse_RelativeMove(xValue,yValue) 
startTime := A_TickCount 
}
; You need this code at the bottom of your script, no need to change anything.
SendMouse_RelativeMove(x, y) 
{  
DllCall("mouse_event", "UInt", 0x01, "UInt", x, "UInt", y)  
}