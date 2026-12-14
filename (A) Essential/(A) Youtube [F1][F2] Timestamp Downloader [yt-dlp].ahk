; file: your_script.ahk

#IfWinNotActive, ahk_exe saturn.us.f3dex2e.exe

; === AUTO UPDATE yt-dlp (once per day) ===
lastUpdateFile := A_ScriptDir . "\yt_dlp_last_update.txt"

FileRead, lastUpdate, %lastUpdateFile%

FormatTime, now,, yyyyMMddHHmmss

if (!FileExist(lastUpdateFile) || (now - lastUpdate > 1000000))
{
    RunWait, %ComSpec% /c C:\yt-dlp.exe -U,, Hide
    FileDelete, %lastUpdateFile%
    FileAppend, %now%, %lastUpdateFile%
}

;=== CONFIG ===
outputDir := "C:\Users\YourName\Pictures\!!Editing Assets\- SFX Packs\! 0 Herbie Hopps's SMG4 SFX Pack - 3 (Merged)"
savedClipboard := ""
tempOutputDir := ""

;========================
; TIME NORMALIZER
;========================
NormalizeTime(t)
{
    t := Trim(t)
    t := StrReplace(t, " ", "")

    if (t = "")
        return ""

    if RegExMatch(t, "^\d{1,2}:\d{1,2}$")
    {
        parts := StrSplit(t, ":")
        mins := parts[1] + 0
        secs := parts[2] + 0
        return mins . ":" . Format("{:02}", secs)
    }

    if RegExMatch(t, "^\d+$")
    {
        len := StrLen(t)

        if (len = 1)
            return "0:0" . t
        else if (len = 2)
            return "0:" . t
        else if (len = 3)
            return SubStr(t, 1, 1) . ":" . SubStr(t, 2, 2)
        else if (len = 4)
            return SubStr(t, 1, 2) . ":" . SubStr(t, 3, 2)
    }

    return t
}

;========================
; MAKE UNIQUE PREFIX
;========================
MakeTempPrefix()
{
    Random, randPart, 1000, 9999
    return "__YTDLP_TEMP__" . A_Now . "_" . A_TickCount . "_" . randPart . "__"
}

;========================
; FIND FILE BY PREFIX
;========================
FindFileByPrefix(dir, prefix)
{
    foundFile := ""
    Loop, Files, % dir . "\" . prefix . "*", F
    {
        foundFile := A_LoopFileFullPath
    }
    return foundFile
}

;========================
; REMOVE PREFIX FROM FILE
;========================
RenameTempPrefixedFile(fullPath, prefix)
{
    SplitPath, fullPath, fileName, dir
    newName := RegExReplace(fileName, "^" . RegExEscape(prefix))
    newPath := dir . "\" . newName

    if (newPath != fullPath)
    {
        FileMove, %fullPath%, %newPath%, 1
        if !ErrorLevel
            return newPath
    }
    return fullPath
}

;========================
; ESCAPE REGEX TEXT
;========================
RegExEscape(str)
{
    static chars := "\.*?+[{|()^$"
    Loop, Parse, chars
        str := StrReplace(str, A_LoopField, "\" . A_LoopField)
    return str
}

;========================
; RESTORE ORIGINAL CLIPBOARD
;========================
RestoreSavedClipboard()
{
    global savedClipboard
    Clipboard := savedClipboard
    savedClipboard := ""
}

;========================
; DOWNLOAD AND GET FINAL FILE
;========================
DownloadWithAutoTitle(cmd, dir, prefix, keepOpen := false)
{
    if (keepOpen)
        RunWait, %ComSpec% /k %cmd%, ,
    else
        RunWait, %ComSpec% /c %cmd%, ,

    downloadedFile := FindFileByPrefix(dir, prefix)
    if (downloadedFile = "")
        return ""

    finalFile := RenameTempPrefixedFile(downloadedFile, prefix)
    return finalFile
}

;========================
; GLOBAL MODE FLAG
;========================
keepCmdOpen := false

;========================
; F1 = MP4 GUI
;========================
F1::
    savedClipboard := ClipboardAll
    tempOutputDir := ""
    Send, ^c
    ClipWait, 1
    link := Clipboard
    keepCmdOpen := false

    Gui, New, , Save As yt-dlp -U
    Gui, Add, Text, x10 y10, Enter filename (without extension):
    Gui, Add, Edit, vfileName x10 y30 w300 h20
    Gui, Add, Text, x10 y60, Start time:
    Gui, Add, Edit, vstartTime x10 y80 w140 h20
    Gui, Add, Text, x160 y60, End time:
    Gui, Add, Edit, vendTime x160 y80 w140 h20
    Gui, Add, Button, x10 y110 w100 h30 Default gSubmitMP4, OK
    Gui, Add, Button, x120 y110 w100 h30 gCancelMP4, Cancel
    Gui, Add, Button, x270 y118 w18 h18 gSubmitMP4PickFolder, …
    Gui, Add, Button, x292 y118 w18 h18 gSubmitMP4KeepOpen, □
    Gui, Show, w320 h150
return

SubmitMP4PickFolder:
    FileSelectFolder, tempOutputDir, , 3, Select download folder
    if (tempOutputDir = "")
        return
    keepCmdOpen := false
    Gosub, SubmitMP4
return

SubmitMP4KeepOpen:
    keepCmdOpen := true
    Gosub, SubmitMP4
return

SubmitMP4:
    Gui, Submit, NoHide
    fileName := Trim(fileName)
    if (fileName != "")
        Clipboard := fileName
    startTime := NormalizeTime(startTime)
    endTime := NormalizeTime(endTime)
    activeOutputDir := (tempOutputDir != "" ? tempOutputDir : outputDir)

    if (fileName = "")
    {
        prefix := MakeTempPrefix()
        outputTarget := activeOutputDir . "\" . prefix . "%(title)s.%(ext)s"
    }
    else
    {
        outputTarget := activeOutputDir . "\" . fileName . ".mp4"
    }

    cmd := "C:\yt-dlp.exe --js-runtimes deno -f ""bv*[vcodec^=avc]+ba[ext=m4a]/b[ext=mp4]/b"" --merge-output-format mp4 --embed-thumbnail --no-mtime -o """ . outputTarget . """ "

    if (startTime != "" && endTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-ss " . startTime . " -to " . endTime . """"
    }
    else if (startTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-ss " . startTime . """"
    }
    else if (endTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-to " . endTime . """"
    }

    cmd .= " " . link

    if (fileName = "")
    {
        finalFile := DownloadWithAutoTitle(cmd, activeOutputDir, prefix, keepCmdOpen)

        if (finalFile != "" && FileExist(finalFile))
        {
            SplitPath, finalFile, , , , finalNameNoExt
            if (finalNameNoExt != "")
                Clipboard := finalNameNoExt
            Run, % "explorer.exe /select,""" finalFile """"
        }
        else
            Run, %activeOutputDir%
    }
    else
    {
        if (keepCmdOpen)
            RunWait, %ComSpec% /k %cmd%, ,
        else
            RunWait, %ComSpec% /c %cmd%, ,

        if FileExist(outputTarget)
            Run, % "explorer.exe /select,""" outputTarget """"
        else
            MsgBox, Error: File not found
    }

    Gui, Destroy
    RestoreSavedClipboard()
    tempOutputDir := ""
    keepCmdOpen := false
return

CancelMP4:
    Gui, Destroy
    RestoreSavedClipboard()
    tempOutputDir := ""
    keepCmdOpen := false
return

;========================
; F2 = MP3 GUI
;========================
F2::
    savedClipboard := ClipboardAll
    tempOutputDir := ""
    Send, ^c
    ClipWait, 1
    link := Clipboard
    keepCmdOpen := false

    Gui, New, , Save As yt-dlp -U
    Gui, Add, Text, x10 y10, Enter filename (without extension):
    Gui, Add, Edit, vfileName x10 y30 w300 h20
    Gui, Add, Text, x10 y60, Start time:
    Gui, Add, Edit, vstartTime x10 y80 w140 h20
    Gui, Add, Text, x160 y60, End time:
    Gui, Add, Edit, vendTime x160 y80 w140 h20
    Gui, Add, Button, x10 y110 w100 h30 Default gSubmitMP3, OK
    Gui, Add, Button, x120 y110 w100 h30 gCancelMP3, Cancel
    Gui, Add, Button, x270 y118 w18 h18 gSubmitMP3PickFolder, …
    Gui, Add, Button, x292 y118 w18 h18 gSubmitMP3KeepOpen, □
    Gui, Show, w320 h150
return

SubmitMP3PickFolder:
    FileSelectFolder, tempOutputDir, , 3, Select download folder
    if (tempOutputDir = "")
        return
    keepCmdOpen := false
    Gosub, SubmitMP3
return

SubmitMP3KeepOpen:
    keepCmdOpen := true
    Gosub, SubmitMP3
return

SubmitMP3:
    Gui, Submit, NoHide
    fileName := Trim(fileName)
    if (fileName != "")
        Clipboard := fileName
    startTime := NormalizeTime(startTime)
    endTime := NormalizeTime(endTime)
    activeOutputDir := (tempOutputDir != "" ? tempOutputDir : outputDir)

    if (fileName = "")
    {
        prefix := MakeTempPrefix()
        outputTarget := activeOutputDir . "\" . prefix . "%(title)s.%(ext)s"
    }
    else
    {
        outputTarget := activeOutputDir . "\" . fileName . ".mp3"
    }

    cmd := "C:\yt-dlp.exe --js-runtimes deno -x --audio-format mp3 --embed-thumbnail --no-mtime -o """ . outputTarget . """ "

    if (startTime != "" && endTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-ss " . startTime . " -to " . endTime . """"
    }
    else if (startTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-ss " . startTime . """"
    }
    else if (endTime != "")
    {
        cmd .= " --external-downloader ffmpeg --external-downloader-args ""ffmpeg_i:-to " . endTime . """"
    }

    cmd .= " " . link

    if (fileName = "")
    {
        finalFile := DownloadWithAutoTitle(cmd, activeOutputDir, prefix, keepCmdOpen)

        if (finalFile != "" && FileExist(finalFile))
        {
            SplitPath, finalFile, , , , finalNameNoExt
            if (finalNameNoExt != "")
                Clipboard := finalNameNoExt
            Run, % "explorer.exe /select,""" finalFile """"
        }
        else
            Run, %activeOutputDir%
    }
    else
    {
        if (keepCmdOpen)
            RunWait, %ComSpec% /k %cmd%, ,
        else
            RunWait, %ComSpec% /c %cmd%, ,

        if FileExist(outputTarget)
            Run, % "explorer.exe /select,""" outputTarget """"
        else
            MsgBox, Error: File not found
    }

    Gui, Destroy
    RestoreSavedClipboard()
    tempOutputDir := ""
    keepCmdOpen := false
return

CancelMP3:
    Gui, Destroy
    RestoreSavedClipboard()
    tempOutputDir := ""
    keepCmdOpen := false
return

#IfWinNotActive