GroupAdd Browsers, ahk_exe chrome.exe
GroupAdd Browsers, ahk_exe brave.exe
GroupAdd Browsers, ahk_exe Firefox.exe
GroupAdd Browsers, ahk_exe LibreWolf.exe
GroupAdd Browsers, ahk_exe msedge.exe
GroupAdd Browsers, ahk_exe opera.exe
; Add as many as you use...

return ; End of auto-execute

!m::OpenInCurrentBrowser("https://temp-mail.org/en/")

OpenInCurrentBrowser(Url) {
    if (WinActive("ahk_group Browsers")) {
        WinGet path, ProcessPath
        Run % path " """ Url """"
    } else {
        Run % Url
    }
}