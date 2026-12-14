;=== CONFIG ===
; Define the output directory without a trailing backslash to avoid potential issues
outputDir := "C:\Users\YourName\Pictures\!!Editing Assets\- SFX Packs\! 0 Herbie Hopps's SMG4 SFX Pack - 3 (Merged)"

;=== MP4 ===;
F1::
    ; Copy the selected text (YouTube link)
    Send, ^c
    ClipWait, 1

    link := Clipboard

    ; Prompt for filename (without extension)
    InputBox, fileName, Save As yt-dlp -U, Enter filename (without extension):
    if ErrorLevel
        return

    ; Build full path with .mp4 extension
    filePath := outputDir . "\" . fileName . ".mp4"

    ; yt-dlp command to download video as MP4
    ytDlpCommand := "C:\yt-dlp.exe -f ""bv*[vcodec^=avc]+ba[ext=m4a]/b[ext=mp4]/b"" --merge-output-format mp4 --embed-thumbnail --no-mtime -o """ . filePath . """ " . link

    ; Run and wait for download to finish
    RunWait, %ComSpec% /c %ytDlpCommand%, , 

    ; Show the file path for debugging
    MsgBox, File path: %filePath%

    ; Check if the file exists before opening Explorer
    if FileExist(filePath)
    {
        ; Open Explorer with the file selected
        Run, % "explorer.exe /select," filePath
    }
    else
    {
        MsgBox, Error: File not found at %filePath%
    }
return

;=== MP3 ===;
F2::
    ; Copy the selected text (YouTube link)
    Send, ^c
    ClipWait, 1

    link := Clipboard

    ; Prompt for filename (without extension)
    InputBox, fileName, Save As yt-dlp -U, Enter filename (without extension):
    if ErrorLevel
        return

    ; Build full path with .mp3 extension
    filePath := outputDir . "\" . fileName . ".mp3"

    ; yt-dlp command to download audio as MP3
    ytDlpCommand := "C:\yt-dlp.exe -x --audio-format mp3 --embed-thumbnail --no-mtime -o """ . filePath . """ " . link

    ; Run and wait for download to finish
    RunWait, %ComSpec% /c %ytDlpCommand%, , 

    ; Show the file path for debugging
    ;MsgBox, File path: %filePath%

    ; Check if the file exists before opening Explorer
    if FileExist(filePath)
    {
        ; Open Explorer with the file selected
        Run, % "explorer.exe /select," filePath
    }
    else
    {
        MsgBox, Error: File not found at %filePath%
    }
return