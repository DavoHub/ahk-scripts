/*
yt-dlp -f "bestvideo+bestaudio" --merge-output-format mp4 --no-mtime -o "~/Downloads/%(title)s.%(ext)s" https://www.youtube.com/watch?v=9ov9DvOvjnE
*/

;=== MP4 ===;
F1::
    ; Copy the selected text (YouTube link)
    Send, ^c
    ClipWait, 1 ; Wait for the clipboard to contain data

    ; Get the clipboard content (the YouTube link)
    link := Clipboard

    ; Define the yt-dlp command with the link
    ytDlpCommand := "C:\yt-dlp.exe -f ""bv*[vcodec^=avc]+ba[ext=m4a]/b[ext=mp4]/b"" --merge-output-format mp4 --embed-thumbnail --no-mtime -o ""C:\Users\%USERNAME%\Downloads\%(title)s.%(ext)s"" " . link

    ; Run the command in a normal command prompt window to see progress
    Run, %ComSpec% /c %ytDlpCommand%, , 

    return


;=== MP3 ===;
F2::
    ; Copy the selected text (YouTube link)
    Send, ^c
    ClipWait, 1 ; Wait for the clipboard to contain data

    ; Get the clipboard content (the YouTube link)
    link := Clipboard

    ; Define the yt-dlp command for MP3
    ytDlpCommand := "C:\yt-dlp.exe -x --audio-format mp3 --embed-thumbnail --no-mtime -o ""C:\Users\%USERNAME%\Downloads\%(title)s.%(ext)s"" " . link

    ; Run the command in a normal command prompt window to see progress
    Run, %ComSpec% /c %ytDlpCommand%, , 

    return

; /c - window disapears when done   |   /k - window stays 



















/*
^1::
    ; Copy the selected text (YouTube link)
    Send, ^c
    ClipWait, 1 ; Wait for the clipboard to contain data

    ; Get the clipboard content (the YouTube link)
    link := Clipboard

    ; Define the yt-dlp command with the link
    ytDlpCommand := "C:\yt-dlp.exe -f ""bestvideo+bestaudio"" --merge-output-format mp4 --no-mtime -o ""~/Downloads/%(title)s.%(ext)s"" " . link

    ; Run the command in a normal command prompt window to see progress
    Run, %ComSpec% /k %ytDlpCommand%, , 

    return
*/

