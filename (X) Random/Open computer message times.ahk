#NoEnv ; Recommended for performance and compatibility with future AutoHotkey releases.

#Warn ; Enable warnings to assist with detecting common errors.

SendMode Input ; Recommended for new scripts due to its superior speed and reliability.

SetWorkingDir %A_ScriptDir% ; Ensures a consistent starting directory.

#SingleInstance,Force ;Only launch 1 instance of this script.

SetBatchLines, -1








if (A_Hour < 12 AND A_Hour >= 5)

{

TrayTip Welcome Mr. Your Name, Good Morning, 3.5, 16

}

else if (A_Hour == 20 AND A_Min <= 29)

{
TrayTip Welcome Mr. Your Name, Good Evening, 3.5, 16

}

else if (A_Hour >= 12 AND A_Hour <= 19)

{

TrayTip Welcome Mr. Your Name, Good Afternoon, 3.5, 16

}

else if (A_Hour == 20 AND A_Min >= 30)

{

TrayTip Welcome Mr. Your Name, Good Night, 3.5, 16

}

else if (A_Hour >= 21 OR A_Hour < 5)

{

TrayTip Welcome Mr. Your Name, Good Night, 3.5, 16

}

else

{

TrayTip [Welcome Mr. Your Name, Good Show, 3.5, 16

}

























;if (A_Hour < 12 AND A_Hour >= 5)

;{

;MsgBox,,, Good Morning`, Your Name, 3.5

;}

;else if (A_Hour == 20 AND A_Min <= 29)

;{

;MsgBox,,, Good Afternoon`, Your Name, 3.5

;}

;else if (A_Hour >= 12 AND A_Hour <= 19)

;{

;MsgBox,,, Good Afternoon`, Your Name, 3.5

;}

;else if (A_Hour == 20 AND A_Min >= 30)

;{

;MsgBox,,, Good Night`, Your Name, 3.5

;}

;else if (A_Hour >= 21 OR A_Hour < 5)

;{

;MsgBox,,, Good Night`, Your Name, 3.5

;}

;else

;{

;MsgBox,,, Good time of day`, Your Name, 3.5

;}