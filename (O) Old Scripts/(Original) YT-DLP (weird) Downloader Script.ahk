;#Requires AutoHotkey v1
#Persistent
#NoTrayIcon
Process, Priority, , L
SetBatchLines, -1
FilenameVid	:="C:\Users\YourName\Desktop\ffmpeg\bin\YTDL\vid\%(title)s_%(id)s.%(ext)s"
FilenameAud	:="C:\Users\YourName\Desktop\ffmpeg\bin\YTDL\aud\%(title)s-%(id)s.%(ext)s"
FolderOpenVid	:="C:\Users\YourName\Desktop\ffmpeg\bin\YTDL\vid\"
FolderOpenAud	:="C:\Users\YourName\Desktop\ffmpeg\bin\YTDL\aud\"
FFmpegPath	:="C:\Users\YourName\Desktop\ffmpeg\bin\"

;Ctrl+Win+Alt+D		= download video
$^1::
Send ^c
CLIPSAVED := Clipboard
COMMANDS =
(join&
cd /d "%FFmpegPath%"
;=SAVE AS MP3(4?)=: start yt-dlp -o %FilenameAud% --verbose --ignore-errors --no-check-certificate --encoding utf8 -f bestaudio -x --audio-format mp3 --audio-quality 0 -- "%CLIPSAVED%"
;saves as m4a:
start yt-dlp -o %FilenameVid% --verbose --ignore-errors --no-check-certificate --encoding utf8 --all-subs --sub-format=best --write-annotations --format "bestvideo+bestaudio/best" -- "%CLIPSAVED%"
)
Run, %comspec% /c %COMMANDS%
Run, "%FolderOpenVid%"
return

;=

;Ctrl+Win+Alt+A		= audio download
$^2::
Send ^c
CLIPSAVED := Clipboard
COMMANDS =
(join&
cd /d "%FFmpegPath%"
start yt-dlp -o %FilenameAud% --verbose --ignore-errors --no-check-certificate --encoding utf8 -f bestaudio[ext=m4a] -- "%CLIPSAVED%"
)
Run, %comspec% /c %COMMANDS%
Run, "%FolderOpenAud%"
return








;Ctrl+Win+Alt+S		= stream video
$^#!s::
CLIPSAVED := Clipboard
Run, "C:\Program Files\SMPlayer\smplayer.exe" "%CLIPSAVED%"
return

;Ctrl+Win+Alt+U		= update YT-DLP
$^#!u::
Run, "%HOMEPATH%\.smplayer\yt-dlp.exe" -U
Run, "C:\ABC\ffmpeg\bin\yt-dlp.exe" -U
return