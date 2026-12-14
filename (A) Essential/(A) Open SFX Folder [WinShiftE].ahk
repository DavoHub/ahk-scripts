#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
		Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
			ExitApp
			} 



#+E::run, C:\Users\YourName\Pictures\!!Editing Assets\- SFX Packs