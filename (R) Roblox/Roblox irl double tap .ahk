$/::
    KeyWait /, T.2             ;wait for / to be released within 200 ms
    If !ErrorLevel              
        KeyWait /, D T.2       ;wait for / to be held down again within 200 ms
        If !ErrorLevel          
            CheckKeysToHold()
    If ErrorLevel              ;if / was not double tapped
        Send /
Return

CheckKeysToHold()
{
KeysToWait := []
HoldKeys := ""

While GetKeyState("/", "P")
{
    Loop 0xFF ;loop 256 in hex
    {
        KeyList := "VK" Format("{:02X}", 0x100 - A_Index) ;list vk keys
        Key := GetKeyname(KeyList)                        ;get name of vk key
        If !Key or (Key = "/")                            ;ignore empty keys or /
            continue
        If GetKeyState(Key, "P") && !InStr(HoldKeys, "{ " Key "  Down }") ; if a key is pressed and is not in %holdkeys%
        {
            KeysToWait.Push(Key)                 ; array of keys to wait for
            HoldKeys .= "{ " Key "  Down }"      ; concatenate keys to hold down
        }
    }
}
for i, v in KeysToWait
    KeyWait %v%          ;wait for all keys to be released before holding it down
Send %HoldKeys%          ;send keys to hold down
Input UserInput, L1 V    ;wait for any input
if (ErrorLevel = "Max")
for i, v in KeysToWait
Send {%v% up}            ;release keys that were down
}