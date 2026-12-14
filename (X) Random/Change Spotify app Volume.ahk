#NoEnv
#Warn
#SingleInstance, Force
#MaxHotkeysPerInterval 2000

s & Volume_Up::Run, nircmd changeappvolume spotify.exe +0.05
s & Volume_Down::Run, nircmd changeappvolume spotify.exse -0.05