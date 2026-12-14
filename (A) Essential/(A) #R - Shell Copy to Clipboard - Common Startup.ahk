#Persistent
#NoEnv

~#r::  ; When Win+R is pressed, the tilde (~) allows the native action to pass through
{
    Clipboard := "shell:common startup"  ; Copies 'shell:common startup' to clipboard
    Return
}
