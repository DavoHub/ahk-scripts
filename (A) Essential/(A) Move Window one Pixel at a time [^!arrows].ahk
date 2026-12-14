;ctrl alt arrows, small movements
!^Up::                                                   
  WinGetPos wgX,wgY,,,A
  WinMove A,,wgX,wgY-1
Return

!^Down::                                                
  WinGetPos wgX,wgY,,,A
  WinMove A,,wgX,wgY+1
Return

!^Left::                                                 
  WinGetPos wgX,wgY,,,A
  WinMove A,,wgX-1,wgY
Return

!^Right::                                                
  WinGetPos wgX,wgY,,,A
  WinMove A,,wgX+1,wgY
Return


;ctrl alt SHIFT arrows, bigger movements with speed boost after 4 seconds
!^+Up::                                                  
  Speed := 10
  MoveWindow("Up")
Return

!^+Down::                                                
  Speed := 10
  MoveWindow("Down")
Return

!^+Left::                                                 
  Speed := 10
  MoveWindow("Left")
Return

!^+Right::                                                
  Speed := 10
  MoveWindow("Right")
Return

MoveWindow(direction) {
    static Speed := 10
    static SpeedBoostTimer := 0
    SetTimer, SpeedBoost, 100
    SpeedBoostTimer := A_TickCount
    
    While GetKeyState("LShift", "P") && GetKeyState("LCtrl", "P") && GetKeyState("LAlt", "P") {
        WinGetPos wgX, wgY,,, A
        
        if (direction = "Up")
            WinMove A,, wgX, wgY - Speed
        else if (direction = "Down")
            WinMove A,, wgX, wgY + Speed
        else if (direction = "Left")
            WinMove A,, wgX - Speed, wgY
        else if (direction = "Right")
            WinMove A,, wgX + Speed, wgY

        Sleep, 50  ; Control the speed of movement
    }

    SetTimer, SpeedBoost, Off
    Speed := 10  ; Reset speed when the keys are released
}

SpeedBoost:
    if (A_TickCount - SpeedBoostTimer >= 4000) {
        Speed := 30  ; Increase the speed after 4 seconds
    }
Return
