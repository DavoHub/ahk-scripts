+`::
Loop {

Mousemove coordinates 493, 468
Click, down

Mousemove other coordinates 368, 464
Click, up

Sleep 100

Send, ^+c

Sleep 1000

click, 1009, 416, 2   ;double click answer in new tab

sleep 300

Send, ^c
sleep 50
Send, ^2
sleep 100

click, 526, 472   ;click answer box
Send ^v
sleep 100
click, 423, 522   ;click submit

sleep 200
click, 1102, 662
click, 1291, 628   ;incase wrong click


Sleep 288000

}

return

