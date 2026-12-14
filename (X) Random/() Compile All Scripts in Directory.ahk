#SingleInstance Force

compiler := "Ahk2Exe.exe"
bin := "Unicode 64-bit.bin"
mpress := "1"
directory_compiler := "Z:\AutoHotkey_1.1.30.01\Compiler\"
directory_in := "Z:\Source\"
directory_out := "Z:\Target\"

count := 1
FileList = ; Initialize to be blank.
Loop, Files, %directory_in%*.ahk
    {
    if A_LoopFileName = compile.ahk ; Ignore this script in the compiling process. 
        {
        count := count - 1
        Continue
        }
    FileList = %FileList%%A_LoopFileName%`n
    inverse_count := count := count + 1
    }
If FileList =
    {
    MsgBox, 262192, Error, No Files Found!
    Exit
    }
Sort, FileList

Progress, R1-%count%,, %inverse_count% files to be compiled..., Compiling %count% files
Loop, parse, FileList, `n
    {    
    if A_LoopField != ; Ignore the blank item at the end of the list.
        {
        SplitPath, A_LoopField , , , , cleaname
        RunWait %directory_compiler%%compiler% /in "%directory_in%%cleaname%.ahk" /out "%directory_out%%cleaname%.exe" /bin "%directory_compiler%%bin%" /mpress "%mpress%"
        Progress, %A_Index%,, %inverse_count% files to be compiled..., Compiling %count% files
        inverse_count := inverse_count - 1
        }
    Else
        {
        Progress, OFF
        MsgBox, 262208, Success, %count% Files Compiled!
        Break
        }
    }