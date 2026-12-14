;=== RANDOM EMAIL GENERATOR WITH SHORTCUT ===;

!+r::
    String := ""  ; Clear the string variable
    Random, randNum, 7, 9  ; Generate a random number between 7 and 9 for string length
    Loop, %randNum% {
        Random, randChar, 97, 122  ; ASCII codes for lowercase letters (a-z)
        String .= Chr(randChar)
    }
    String .= "@gmail.com"
    SendInput, %String%  ; Paste the generated string wherever the cursor is
    ; MsgBox, % "Random email generated and pasted:`n" String
return

