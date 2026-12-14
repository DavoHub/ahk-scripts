f::
Gui,1:-border
Gui, Margin, 0, 0
Gui, Add, Picture, w700 h-1 x0 y0, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\smash bros sky (2).jpg
Gui, Add, Picture, w200 h-1 x25 y25 gJellyfinButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\cookie death real.jpg
Gui, Add, Picture, w200 h-1 x250 y25 gNetflixButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\Joycons blue sillouette.png
Gui, Add, Picture, w200 h-1 x475 y25 gHuluButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\lindamood percentages.jpg
Gui, Add, Picture, w200 h-1 x25 y250 gPrimeVideoButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\microsoft word excel hebrew letters.jpg
Gui, Add, Picture, w200 h-1 x250 y250 gDisneyPlusButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\Oh thats a severed head toilet.jpg
Gui, Add, Picture, w200 h-1 x475 y250 gParamountPlusButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\REAL PERRY.jpg
Gui, Add, Picture, w200 h-1 x25 y475 gHBOMaxButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\SACROFICE PROFESSOR BRIDGE.jpg
Gui, Add, Picture, w200 h-1 x250 y475 gPeacockButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\uno reverse meme.jpg
Gui, Add, Picture, w200 h-1 x475 y475 gYoutubeButton, C:\Users\YourName\Pictures\AutoHotkey Media Services Launcher\SACROFICE PROFESSOR BRIDGE.jpg
Gui, Show, xCenter, yCenter
Gui +LastFound +OwnDialogs +AlwaysOnTop
return
JellyfinButton:
Run, D:\Program Files\Jellyfin\Jellyfin Media Player\JellyfinMediaPlayer.exe
Gui, Hide
return
NetflixButton:
Run, C:\Users\lojo9\AppData\Roaming\Microsoft\Windows\Start Menu\Netflix.lnk
Gui, Hide
Sleep, 1000
Send, #+{Enter}
return
HuluButton:
Run, C:\Users\lojo9\AppData\Roaming\Microsoft\Windows\Start Menu\Hulu.lnk
Gui, Hide
Sleep, 1000
Send, {f11}
return
PrimeVideoButton:
Run, C:\Users\lojo9\AppData\Roaming\Microsoft\Windows\Start Menu\Prime Video.lnk
Gui, Hide
Sleep, 1000
Send, {f11}
return
DisneyPlusButton:
Run, C:\Program Files\WindowsApps\Disney.37853FC22B2CE_1.39.3.0_x64__6rarf9sa4v8jt\DisneyPlus.exe
Gui, Hide
Sleep, 1000
Send, #+{Enter}
return
ParamountPlusButton:
Run, C:\Users\lojo9\Pictures\AutoHotkey Media Services Launcher\Paramount+ - Shortcut.lnk
Gui, Hide
Sleep, 1000
Send, {f11}
return
HBOMaxButton:
Run, firefox.exe -new-window https://www.hbomax.com/
Gui, Hide
Sleep, 1000
Send, {f11}
return
PeacockButton:
Run, firefox.exe -new-window https://www.peacocktv.com/
Gui, Hide
Sleep, 1000
Send, {f11}
return
YoutubeButton:
Run, firefox.exe -new-window https://www.youtube.com
Gui, Hide
Sleep, 1000
Send, {f11}
return