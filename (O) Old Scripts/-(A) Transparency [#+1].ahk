;^7::WinSet, Transparent, 150, A

#+1::
  Menu, Transparency, Add, 255, SetTrans
  Menu, Transparency, Add, 190, SetTrans
  Menu, Transparency, Add, 125, SetTrans
  Menu, Transparency, Add, 65, SetTrans
  Menu, Transparency, Show
Return

SetTrans:     ; subroutine run by menu item
  Sleep 100   ; delay 100 milliseconds  
  WinSet, Transparent, %A_ThisMenuItem%, A
Return