; Define the morse code dictionary
morse := {
(Join,
    A: ".-,"
    B: "-...,"
    C: "-.-.,"
    D: "-..,"
    E: ".,"
    F: "..-,"
    G: "--.,"
    H: "....,"
    I: "..,"
    J: ".---,"
    K: "-.-,"
    L: ".-..,"
    M: "--,"
    N: "-.,"
    O: "---,"
    P: ".--.,"
    Q: "--.-,"
    R: ".-.,"
    S: "...,"
    T: "-,"
    U: "..-,"
    V: "...-,"
    W: ".--,"
    X: "-..-,"
    Y: "-.--,"
    Z: "--..,"
    1: ".----,"
    2: "..---,"
    3: "...--,"
    4: "....-,"
    5: ".....,"
    6: "-....,"
    7: "--...,"
    8: "---..,"
    9: "----.,"
    " ": " "
)}

F1::
    ; Get the input text
    InputBox, input, Morse, Enter the text to translate to morse code::

    ; Translate the input text to morse code
    loop, parse, input
    {
        char := A_LoopField
        morse_code := morse[char]
        loop, parse, morse_code
        {
            char := A_LoopField
            if (char = ".")
            {
                SetCapsLockState, On
                Sleep 150
                SetCapsLockState, Off
                Sleep 100
            }
            else if (char = "-")
            {
                SetCapsLockState, On
                Sleep 600
                SetCapsLockState, Off
                Sleep 100
            }
            else if (char = " ")
                Sleep 200
        }
    }
Return