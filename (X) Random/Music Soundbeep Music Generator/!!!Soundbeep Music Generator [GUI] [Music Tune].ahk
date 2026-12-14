OctavesDown=0 ; recommended
File=Ringtone.ahk
d=4
o=6
b=63

^q::
FileDelete, %File%
InputBox, rttl, RTTL Music, Type the Ringtone in RTTTL Format (Ringing Tones Text Transfer Language - Nokia Phones)`nGet lots of them from http://www.free-ringtones.uk.com/free-nokia-ringtones.html.`nThe result is 1 Octave down the correct: Makes it less Gay. Edit the script to change this.
StringSplit, style, rttl , :
if style0=3
{
    FileAppend, `; Ringtone: %style1%`n , %File%
    style1=%style2%
    style2=%style3%
}
if style0=1
{
    style2=%style1%
    style1=""
}
Loop, Parse, style1, `,
{
    LoopField=%A_LoopField%
    ifinstring, LoopField, `=
    {
        StringSplit, Array, LoopField, =
        if Array1=d
            d:=Array2
        if Array1=o
            o:=Array2
        if Array1=b
            b:=Array2
    }
}
Loop, Parse, style2, `,
{
    to:=o
    td:=d
    note=
    loop 7
        Array%A_Index%=

    LoopField=%A_LoopField%

    StringSplit, Array, LoopField

    if not Array0
        continue

    if Array%Array0% is integer
    {
        to:=Array%Array0%
        Array0--
    }
    if Array1 is integer
    {
        if Array2 is integer
            td=%Array1%%Array2%
        else
            td=%Array1%
    }
    if Array%Array0%=.
    {
        td:=td/1.5
    }

    if Array1 is integer
    {
        if Array2 is integer
        {
            if Array4=#
                note=%Array3%%Array4%
            else
                note=%Array3%
            toque(note,to,td)
            continue
        }
        if Array3=#
            note=%Array2%%Array3%
        else
            note=%Array2%
        toque(note,to,td)
        continue
    }
    if Array2=#
        note=%Array1%%Array2%
    else
        note=%Array1%
    toque(note,to,td)
    continue
}
return

toque(note,to,td) {
    global b
    global OctavesDown
    global File
    Dur:=240000/b/td
    Dur:=Round(Dur)
    to-=OctavesDown
    if to=0
    {
        if note=C
            Line=Soundbeep, 16, %Dur%
        if note=C#
            Line=Soundbeep, 17, %Dur%
        if note=D
            Line=Soundbeep, 18, %Dur%
        if note=D#
            Line=Soundbeep, 19, %Dur%
        if note=E
            Line=Soundbeep, 21, %Dur%
        if note=F
            Line=Soundbeep, 22, %Dur%
        if note=F#
            Line=Soundbeep, 23, %Dur%
        if note=G
            Line=Soundbeep, 24, %Dur%
        if note=G#
            Line=Soundbeep, 26, %Dur%
        if note=A
            Line=Soundbeep, 27 %Dur%
        if note=A#
            Line=Soundbeep, 29, %Dur%
        if note=B
            Line=Soundbeep, 31, %Dur%
    }
    if to=1
    {
        if note=C
            Line=Soundbeep, 33, %Dur%
        if note=C#
            Line=Soundbeep, 35, %Dur%
        if note=D
            Line=Soundbeep, 37, %Dur%
        if note=D#
            Line=Soundbeep, 39, %Dur%
        if note=E
            Line=Soundbeep, 41, %Dur%
        if note=F
            Line=Soundbeep, 44, %Dur%
        if note=F#
            Line=Soundbeep, 46, %Dur%
        if note=G
            Line=Soundbeep, 49, %Dur%
        if note=G#
            Line=Soundbeep, 52, %Dur%
        if note=A
            Line=Soundbeep, 55 %Dur%
        if note=A#
            Line=Soundbeep, 58, %Dur%
        if note=B
            Line=Soundbeep, 62, %Dur%
    }
    if to=2
    {
        if note=C
            Line=Soundbeep, 65, %Dur%
        if note=C#
            Line=Soundbeep, 69, %Dur%
        if note=D
            Line=Soundbeep, 73, %Dur%
        if note=D#
            Line=Soundbeep, 78, %Dur%
        if note=E
            Line=Soundbeep, 82, %Dur%
        if note=F
            Line=Soundbeep, 87, %Dur%
        if note=F#
            Line=Soundbeep, 92, %Dur%
        if note=G
            Line=Soundbeep, 98, %Dur%
        if note=G#
            Line=Soundbeep, 104, %Dur%
        if note=A
            Line=Soundbeep, 110 %Dur%
        if note=A#
            Line=Soundbeep, 116, %Dur%
        if note=B
            Line=Soundbeep, 123, %Dur%
    }
    if to=3
    {
        if note=C
            Line=Soundbeep, 131, %Dur%
        if note=C#
            Line=Soundbeep, 139, %Dur%
        if note=D
            Line=Soundbeep, 147, %Dur%
        if note=D#
            Line=Soundbeep, 155, %Dur%
        if note=E
            Line=Soundbeep, 165, %Dur%
        if note=F
            Line=Soundbeep, 175, %Dur%
        if note=F#
            Line=Soundbeep, 185, %Dur%
        if note=G
            Line=Soundbeep, 196, %Dur%
        if note=G#
            Line=Soundbeep, 208, %Dur%
        if note=A
            Line=Soundbeep, 220, %Dur%
        if note=A#
            Line=Soundbeep, 233, %Dur%
        if note=B
            Line=Soundbeep, 245, %Dur%
    }
    if to=4
    {
        if note=C
            Line=Soundbeep, 262, %Dur%
        if note=C#
            Line=Soundbeep, 277, %Dur%
        if note=D
            Line=Soundbeep, 294, %Dur%
        if note=D#
            Line=Soundbeep, 311, %Dur%
        if note=E
            Line=Soundbeep, 330, %Dur%
        if note=F
            Line=Soundbeep, 349, %Dur%
        if note=F#
            Line=Soundbeep, 370, %Dur%
        if note=G
            Line=Soundbeep, 392, %Dur%
        if note=G#
            Line=Soundbeep, 415, %Dur%
        if note=A
            Line=Soundbeep, 440, %Dur%
        if note=A#
            Line=Soundbeep, 466, %Dur%
        if note=B
            Line=Soundbeep, 494, %Dur%
    }
    if to=5
    {
        if note=C
            Line=Soundbeep, 1047, %Dur%    ;523
        if note=C#
            Line=Soundbeep, 554, %Dur%
        if note=D
            Line=Soundbeep, 587, %Dur%
        if note=D#
            Line=Soundbeep, 622, %Dur%
        if note=E
            Line=Soundbeep, 659, %Dur%
        if note=F
            Line=Soundbeep, 699, %Dur%
        if note=F#
            Line=Soundbeep, 740, %Dur%
        if note=G
            Line=Soundbeep, 784, %Dur%
        if note=G#
            Line=Soundbeep, 830, %Dur%
        if note=A
            Line=Soundbeep, 880, %Dur%
        if note=A#
            Line=Soundbeep, 932, %Dur%
        if note=B
            Line=Soundbeep, 988, %Dur%
    }
    if to=6
    {
        if note=C
            Line=Soundbeep, 1047, %Dur%
        if note=C#
            Line=Soundbeep, 1109, %Dur%
        if note=D
            Line=Soundbeep, 1175, %Dur%
        if note=D#
            Line=Soundbeep, 1244, %Dur%
        if note=E
            Line=Soundbeep, 1329, %Dur%
        if note=F
            Line=Soundbeep, 1397, %Dur%
        if note=F#
            Line=Soundbeep, 1480, %Dur%
        if note=G
            Line=Soundbeep, 1568, %Dur%
        if note=G#
            Line=Soundbeep, 1660, %Dur%
        if note=A
            Line=Soundbeep, 1760, %Dur%
        if note=A#
            Line=Soundbeep, 1865, %Dur%
        if note=B
            Line=Soundbeep, 1976, %Dur%
    }
    if to=7
    {
        if note=C
            Line=Soundbeep, 2093, %Dur%
        if note=C#
            Line=Soundbeep, 2217, %Dur%
        if note=D
            Line=Soundbeep, 2350, %Dur%
        if note=D#
            Line=Soundbeep, 2489, %Dur%
        if note=E
            Line=Soundbeep, 2637, %Dur%
        if note=F
            Line=Soundbeep, 2793, %Dur%
        if note=F#
            Line=Soundbeep, 2960, %Dur%
        if note=G
            Line=Soundbeep, 3137, %Dur%
        if note=G#
            Line=Soundbeep, 3320, %Dur%
        if note=A
            Line=Soundbeep, 3521, %Dur%
        if note=A#
            Line=Soundbeep, 3729, %Dur%
        if note=B
            Line=Soundbeep, 3951, %Dur%
    }
    if note=p
        Line=sleep, %Dur%
    FileAppend, %Line%`n, %File%
    return
}