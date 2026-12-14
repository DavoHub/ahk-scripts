#e::                                                       ;Open new explorer window at top left
  Run ::{20d04fe0-3aea-1069-a2d8-08002b30309d}
  WinWaitActive This PC
  WinMove This PC,,0,0,SW/2,SH/2
Return