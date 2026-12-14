SetTitleMatchMode, 2

; F2 sends 0 to youtube window
F2::
    YouTubeWinID := WinExist("YouTube ahk_exe chrome.exe")
    if YouTubeWinID
    {
        ControlFocus, , ahk_id %YouTubeWinID%
        ControlSend, , 0, ahk_id %YouTubeWinID%
    }
Return