#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}


^+c::
sleep 10
Send ^c
sleep 100
ClipWait, 2
SelectedText := ""
if (ErrorLevel = 0) {
    SelectedText := Clipboard
}
InputText := ""
KeyWait, Shift, T0.3 ; Wait for up to 200 ms for Shift to be released
if (ErrorLevel = 0) {
    SearchText := SelectedText
} else {
    InputBox, InputText, , "Enter text to prepend:", ,200 ,140    ;horizontal, vertical
    if ErrorLevel {
        return ; User clicked Cancel, so abort the search
    } else if (InputText = "") {
        SearchText := SelectedText
    } else {
        SearchText := InputText . " " . SelectedText
    }
}
if (SearchText = "") {
    return
}
if (InStr(SelectedText, "http") = 1) {
    Run % SelectedText
} else {
    if (InputText ~= "^\w$") {
        if (InputText = "y") {
            Run % "https://www.youtube.com/results?search_query=" EncodeURIComponent(SelectedText)
        } else if (InputText = "i") {
            Run % "chrome.exe -incognito https://www.google.com/search?q=" EncodeURIComponent(SelectedText)
        } else if (InputText = "yi") {
            Run % "chrome.exe -incognito https://www.youtube.com/results?search_query=" EncodeURIComponent(SelectedText)
        } else {
            Run % "https://www.google.com/search?q=" EncodeURIComponent(InputText . " " . SelectedText)
        }
    } else {
        Run % "https://www.google.com/search?q=" EncodeURIComponent(SearchText)
    }
}
return

EncodeURIComponent(Text) {
    document := ComObjCreate("HTMLFile")
    document.write("<meta http-equiv='X-UA-Compatible' content='IE=Edge'>")
    encoded := document.parentWindow.encodeURIComponent(Text)
    ObjRelease(document)
    return encoded
}
