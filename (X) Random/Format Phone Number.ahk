F3::  ; F3 hotkey - copies highlighted text to clipboard and replaces/formats phone number
Clipboard := ""
Send, ^c
ClipWait, 1
Clipboard := RegExReplace(Clipboard,
                                    (LTrim Join`r`n
                                       "x)                     # Options
                                        ^(\+?\d[\h(-]{0,3})?   # Remove country code, '+', ' ' (space), and '('
                                        (\d{3})                # Area code
                                        [\h)-.]{0,3}           # Remove '-', ' ', '.', and ')'
                                        (\d{3})                # Three digits
                                        [\h-.]{0,3}            # Remove '-', ' ', and '.'
                                        (\d{4})                # Four digits"

                                    ), "($2) $3-$4")  ;change stuff here
sleep 100
Send ^v
return

