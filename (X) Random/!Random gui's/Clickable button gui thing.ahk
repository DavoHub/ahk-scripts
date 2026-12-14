Gui, -Border -Caption -ToolWindow +AlwaysOnTop 
Gui, Color, dcdcdc
Gui, Font, S10 w700 cdcdcdc, Inter
Gui, Add, Text, y4 x4 cFF494C gexit, X
inifiles := []
configY := 20
Loop, Files, % A_ScriptDir "\Data\Configs" "\*.ini"
{
    SplitPath, A_LoopFileName,,,, FileName
    inifiles.push(FileName)
    Gui, Add, Text, % "x10 y" configY " cBlack gconfig v" A_Index, % FileName
    configY := configY + 30
}
Gui, Show, h%ConfigY%, NoActivate
return

config()
{
    global inifiles   
    msgbox, 262144, , % "you clicked " inifiles[A_GuiControl]
}
exit()
{
    ExitApp
}