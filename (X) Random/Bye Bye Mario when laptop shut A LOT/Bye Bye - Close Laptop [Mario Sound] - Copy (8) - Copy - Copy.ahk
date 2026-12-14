#Include C:\Users\YourName\Desktop\AutoHotKey\(A) Essential\LidWatcher.ahk

r := Start_LidWatcher()  ;Start waiting for the lid to be opened or closed
OnExit, cleanup
return

cleanup:
  Stop_LidWatcher(r)  ;Stop watching the lid state changes
  ExitApp
return

; This function will be called whenever the lid changes states.
; newstate will be either "opened" or "closed", hopefully self-explanatory.
LidStateChange(poopfart)
{	;put code for startup here


SoundPlay, C:\Users\YourName\Music\Mario 64 ByeBye (coin).wav


}


