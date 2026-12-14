$/::
    CheckKeysToHold()
Return
CheckKeysToHold()
{
KeysToWait := []
HoldKeys := ""
Loop 0xFF
{
    KeyList := "VK" Format("{:02X}", 0x100 - A_Index) ;list vk keys
    Key := GetKeyname(KeyList)
    If !Key or (Key = "/") ;ignore empty keys or /
        continue
    If GetKeyState(Key, "P")
    {
        KeysToWait.Push(Key)
        HoldKeys .= "{ " Key "  Down }"
    }
}
If (HoldKeys = "") ;send / if pressed by itself
{
    Send /
    Return
}
for i, v in KeysToWait
    KeyWait %v% ; wait for all keys to be released before holding it down
Send {/ down}
Sleep 50
Send {/ up}
Send %HoldKeys% ; send key down
Input UserInput, L1 V ; wait for any input
if (ErrorLevel = "Max")
for i, v in KeysToWait
    Send {%v% up} ;release keys that were down
}