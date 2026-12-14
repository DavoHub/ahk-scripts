#MaxThreadsPerHotkey 2
Tab::
	toggle:=!toggle
	While toggle{
		Send E
		Sleep 100
	}
return