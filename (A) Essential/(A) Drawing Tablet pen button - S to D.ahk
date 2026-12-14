#MaxThreadsPerHotkey, 2

#If WinActive("ahk_exe Tahoma2D.exe") 
	                 

F9::
T := !T
If T
 send s 		;first
else
 send b
return





#If