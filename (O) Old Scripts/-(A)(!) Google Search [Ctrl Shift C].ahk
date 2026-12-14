#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}


^+c::Search()

Search() {
    ;bak := ClipboardAll
    query := Clipboard
    Clipboard := ""
    Send ^c
    ClipWait 0
    if (!ErrorLevel)
        query := Clipboard
    if (!query)
        return
    Run % query ~= "^https?:\/\/" ? query
        : "https://www.google.com/search?q=" StrReplace(query, " ", "%20")
    ;Clipboard := bak
}





;delete ;'s to make clipboard save