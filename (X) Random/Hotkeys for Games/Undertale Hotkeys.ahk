;#If WinActive("ahk_exe Among Us.exe") & GetKeyState("CapsLock", "T")

#If WinActive("ahk_exe Undertale.exe")

w::up
a::left
s::down
d::right

q::z
e::x

r:: 	    ;retreat from fight
send {left}
sleep 100
send z
sleep 100
send {down}
sleep 100
send z
return


