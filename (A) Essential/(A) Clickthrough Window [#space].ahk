;heres the tutorial on how to disable the windows space (#space) shortcut from the os

/*
Open Settings App
Click Devices
Click Typing in the left column
Click Advanced keyboard settings at the bottom
Click Language bar options
Choose Advanced Key Settings tab in the popup
Select Between input languages and click Change Key Sequence...
Set both Switch Input Language and Switch Keyboard Layout to Not Assigned
Click OK
*/


CoordMode Mouse                                        ;Mouse uses screen-wide coords
aW:=[]                                                 ;Initialise array to store IDs

#space::                                               ;Trigger key
  MouseGetPos mX,mY,mW                                 ;  Get mouse position
  WinGet wI,ID,A                                       ;  Get active window ID
  For E,V in aW{                                       ;  Loop through stored IDs
    WinGetPos wX,wY,wW,wH,% "ahk_id " aW[A_Index]      ;    Get window positions
    If (mX>wX && mX<wX+wW) && (mY>wY && mY<wY+wH){     ;    If mouse over affected window
      WinSet ExStyle,-0x80020,% "ahk_id " aW[A_Index]  ;      Restore it
      WinActivate % "ahk_id " aW[A_Index]              ;      Activate it to show it worked
      aW.Remove(A_Index)                               ;      Remove window ID from array
      Return                                           ;      Stop here
    }Else If (V=wI)                                    ;    If window is already in the list
      Return                                           ;      Stop here
  }                                                    ;  End loop code
  aW.Push(wI)                                          ;  Add active window to the array
  WinSet ExStyle,+0x80020,% "ahk_id " wI               ;  Set the window style
Return                                                 ;End code block