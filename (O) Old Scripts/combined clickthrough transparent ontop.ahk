#NoEnv
; #Warn ; enable warnings helps detect common errors
SendMode Input
SetWorkingDir %A_ScriptDir%
#SingleInstance Force

SetKeyDelay 50,50


#+space::
{
  Send ^{Space}
  Sleep 300
  Send #{Space}
  Sleep 300
  Send !^{Left}
}


#!space::
{
  Send ^{Space}
  Sleep 300
  Send #{Space}
  Sleep 300
  Send !^{Right}
}

return


#Include (A) Always Ontop [Ctrl Space].ahk
#Include (A) Clickthrough Window [#space].ahk
#Include (A) Window Transparency [Alt Left Right].ahk