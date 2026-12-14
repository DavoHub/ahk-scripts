;------------------------------
;
; Function: LVM_SortItems
;
; Description:
;
;   Sorts a column using specified options.  See the *Remarks* section for more
;   information.
;
; Parameters:
;   
;   p_Column - Zero-based column index. 
;
;   p_SortOptions - AutoHotkey sort options. [Optional]  The default is blank
;       which will sort the column alphabetically in ascending order.  See the
;       *Remarks* section for more information.
;
; Remarks:
;
; * This method of sorting a ListView column is _significantly_ faster than any
;   method that uses the LVM_SORTITEMSEX message.  However, this method is still
;   slower than the the built-in AutoHotkey sort column method.  Use the
;   built-in LV_Modify(i,"Sort") or LV_Modify(i,"SortDesc") commands when/where
;   possible.
;
; * The correct use of the *Count* option when creating the ListView object
;   can significantly improve sorting response when using this function or
;   the built-in LV_ModifyCol(i,"Sort") command. See the *ListView*
;   documentation for more information:
;
;       http://www.autohotkey.com/docs/commands/ListView.htm
;
; * The AutoHotkey *Sort* command is used to sequence the column text in the
;   desired order.  The p_SortOption parameter is used to direct how the *Sort*
;   command operates.  The default value (blank/null) will direct the command to
;   sort is ascending order.  If "R" is specified, the command will sort in
;   reverse (a.k.a. descending) order.  For a complete list of options, see the
;   *Sort* documentation:
;
;       http://www.autohotkey.com/docs/commands/Sort.htm
;
;   Important: Many *Sort* options will conflict with the operation of this
;   function.  Carefully consider each option before using it.  A few options to
;   stay away from:
;
;       (start code)
;       Option  Description         Reason
;       ------  -----------         ------
;       D       Delimiter           The delimiter is determined by this function.
;       F       Custom Function     Don't do it! Write a custom add-on instead.
;       Random  Random              OK, but there is already an add-on for that.
;       U       Remove Duplicates   Duplicate items will not be sorted correctly.
;       Z       Ignore blank        Not applicable for this function.
;       (end) 
;
; Observations:
;
; * On my ancient computer (2004), there is barely a noticeable difference
;   between this function and the built-in LV_ModifyCol(i,"Sort") function when
;   there are less than 5,000 items.  At 10,000 items, the difference is
;   noticeable but not that bad. After 10,000 items, the delay is noticeable
;   and can be significant depending on the number of items to be sorted.
;
; * Using the *Critical* command (not recommended) or *BatchLines -1* before
;   calling this function does improve performance when there a significant 
;   number of items (>1000?).
;
;-------------------------------------------------------------------------------
LVM_SortItems(hLV,p_Column,p_SortOptions="")
    {
    Static Dummy5978
          ,FirstCall:=True
          ,MaxTCHARs:=32768
          ,PtrType
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_TEXT       :=0x1
          ,LVIF_PARAM      :=0x4

          ;-- Messages
          ,LVM_GETITEMTEXTA:=0x102D                     ;-- LVM_FIRST + 45
          ,LVM_GETITEMTEXTW:=0x1073                     ;-- LVM_FIRST + 115
          ,LVM_SETITEMA    :=0x1006                     ;-- LVM_FIRST + 6
          ,LVM_SETITEMW    :=0x104C                     ;-- LVM_FIRST + 76
          ,LVM_SORTITEMS   :=0x1030                     ;-- LVM_FIRST + 48


    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM Structure for LVM_GETITEMTEXT message
    VarSetCapacity(l_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_TEXT,LVITEM,0,"UInt")                   ;-- mask
    NumPut(p_Column, LVITEM,8,"Int")                    ;-- iSubItem
    NumPut(&l_Text,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText
    NumPut(MaxTCHARs,LVITEM,(A_PtrSize=8) ? 32:24,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;-- Load sort table
    ;   Record format: Each sort record contains a 10-byte item field followed
    ;   by the text field.  For example:
    ;
    ;       0000001474The Cure - LoveSong
    ;       0000001475Sade - Nothing Comes Between Us
    ;
    l_SortTable:=""
    Loop % LVM_GetItemCount(hLV)
        {
        NumPut(A_Index-1,LVITEM,4,"Int")                ;-- iItem
        SendMessage
            ,% A_IsUnicode ? LVM_GETITEMTEXTW:LVM_GETITEMTEXTA
            ,% A_Index-1
            ,&LVITEM
            ,,ahk_id %hLV%

        ;-- Ensure that the internally-stored length is set correctly
        VarSetCapacity(l_Text,-1)

        ;-- Add to sort table
        l_SortTable.=((A_Index>1) ? "`n":"")
            . SubStr("000000000" . A_Index-1,-9) . l_Text
        }

    ;-- Sort Options
    ;   If the developer specified the "P" (character position) sort option,
    ;   replace it with a new value that takes into consideration the 10-byte
    ;   item field.  Otherwise, add the "P" sort option to reflect the beginning
    ;   of the text field.
    if RegExMatch(p_SortOptions,"i)p[0-9]+",l_RegExOut)
        StringReplace
            ,p_SortOptions
            ,p_SortOptions
            ,%l_RegExOut%,% "P" . SubStr(l_RegExOut,2)+10
     else
        p_SortOptions:="p11 " . p_SortOptions

    ;-- Sort it
    Sort l_SortTable,%p_SortOptions%

    ;-- Define/Populate LVITEM structure for LVM_SETITEM message
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_PARAM,LVITEM,0,"UInt")                  ;-- mask

    ;-- Update lParam on all items
    Loop Parse,l_SortTable,`n
        {
        ;-- Extract item
        l_Item:=SubStr(A_LoopField,1,10)+0

        ;-- Update LVITEM structure
        NumPut(l_Item,   LVITEM,4,"Int")                ;-- iItem
        NumPut(A_Index-1,LVItem,(A_PtrSize=8) ? 40:32,PtrType)
            ;-- lParam
 
        ;-- Set item
        SendMessage
            ,% A_IsUnicode ? LVM_SETITEMW:LVM_SETITEMA
            ,0
            ,&LVITEM
            ,,ahk_id %hLV%
        }

    ;-- Resequence by sorting on lParam
    pCallback:=RegisterCallback("LVM_Int32Sort","Fast")
    SendMessage
        ,LVM_SORTITEMS
        ,True                                           ;-- True=Sort ascending 
        ,pCallback
        ,,ahk_id %hLV%

    ;-- Free memory allocated by RegisterCallback
    DllCall("GlobalFree",PtrType,pCallback)
    }


;------------------------------
;
; Function: LVM_SortItemsEx
;
; Description: 
;
;   Sorts a column using specified options.  See the *Remarks* section for more
;   information.
;
; Parameters:
;   
;   p_Column - Zero-based column index.
;
;   p_SortOptions - AutoHotkey sort options. [Optional]  The default is blank
;       which will sort the column alphabetically in ascending order.  See the
;       *Remarks* section for more information.
;
; Remarks:
;
; * This method of sorting a ListView column is _significantly_ slower than any
;   method that uses the LVM_SORTITEM message. 
;
; * The correct use of the *Count* option when creating the ListView object
;   can improve sorting response when using this function.  See the *ListView*
;   documentation for more information:
;
;       http://www.autohotkey.com/docs/commands/ListView.htm
;
; * If the p_SortOptions parameter contains the default value (null/blank) or
;   "R", the designated column text will be compared using standard "if" tests.
;   Otherwise the AutoHotkey *Sort* will use the values in p_SortOptions to
;   sequence the column text in the desired order.  For a complete list of
;   options, see the *Sort* documentation:
;
;       http://www.autohotkey.com/docs/commands/Sort.htm
;
;   Important: Many *Sort* options will conflict with the operation of this
;   function.  Carefully consider each option before using it.  A few options to
;   stay away from:
;
;       (start code)
;       Option  Description         Reason
;       ------  -----------         ------
;       D       Delimiter           The delimiter is determined by this function.
;       F       Custom Function     Don't do it! Write a custom add-on instead.
;       Random  Random              OK but there is already an add-on for that.
;       U       Remove Duplicates   Duplicate items will not be sorted correctly.
;       Z       Ignore blank        Not applicable for this function.
;       (end)
;
;-------------------------------------------------------------------------------
LVM_SortItemsEx(hLV,p_Column,p_SortOptions="")
    {
    Static LVM_SORTITEMSEX:=0x1051                      ;-- LVM_FIRST + 81

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Define and populate callback data
    ;-- Programming note: Unlike Microsoft structures, l_CallbackData has a 
    ;   fixed size.  The maximum size of each field is used to determine the
    ;   space allocated for each field.  However, the AutoHotkey version and the
    ;   OS will determine what portion of each field is used.
    VarSetCapacity(l_CallbackData,24,0)
    Numput(A_TickCount,   l_CallbackData,0,"Int")       ;-- Request ID (4 bytes)
    Numput(hLV,           l_CallbackData,4,PtrType)     ;-- 4 or 8 bytes
    Numput(p_Column,      l_CallbackData,12,"Int")      ;-- 4 bytes
    NumPut(&p_SortOptions,l_CallbackData,16,PtrType)    ;-- 4 or 8 bytes

    ;-- Sort using LVM_SortItemsEx_Callback
    pCallback:=RegisterCallback("LVM_SortItemsEx_Callback","Fast")
    SendMessage LVM_SORTITEMSEX,&l_CallbackData,pCallback,,ahk_id %hLV%
    
    ;-- Free memory allocated by RegisterCallback
    DllCall("GlobalFree",PtrType,pCallback)
    }


;------------------------------
;
; Function: LVM_SortItemsEx_Callback
;
; Description: 
;
;   Callback function for the LVM_SortItemsEx function.
;
;-------------------------------------------------------------------------------
LVM_SortItemsEx_Callback(p_Item1,p_Item2,pvData)
    {
    Static Dummy3763
          ,FirstCall:=True
          ,MaxTCHARs:=65535
          ,PtrType
          ,sizeofLVITEM

          ,s_RequestID
          ,s_hLV
          ,s_Column
          ,s_SortOptions
          ,s_Text

          ,LVITEM
            ;-- ##### Document this

          ;-- LVITEM flags
          ,LVIF_TEXT   :=0x1

          ;-- Messages
          ,LVM_GETITEMA:=0x1005                         ;-- LVM_FIRST + 5
          ,LVM_GETITEMW:=0x104B                         ;-- LVM_FIRST + 75)

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Check Request ID
    if (s_RequestID<>l_RequestID:=NumGet(pvData+0,0,"Int"))
        {
        ;-- New request
        s_RequestID:=l_RequestID

        ;-- Collect handles, pointers, and values
        s_hLV       :=NumGet(pvData+0,4,PtrType)        ;-- 4 or 8 bytes
        s_Column    :=NumGet(pvData+0,12,"Int")         ;-- 4 bytes
        pSortOptions:=NumGet(pvData+0,16,PtrType)       ;-- 4 or 8 bytes

        ;-- Collect sort options
        ;-- Programming note: If converting to AutoHotkey_L, just use StrGet
        ;   here.
        if A_IsUnicode
            {
            nSize:=DllCall("lstrlenW","UInt",pSortOptions)
                ;-- Length of string in TCHARS.  Size does NOT includes
                ;   terminating null character.
    
            ;-- Get/Return Unicode string
            VarSetCapacity(s_SortOptions,(nSize*2)+1,0)
            DllCall("lstrcpynW","Str",s_SortOptions,"UInt",pSortOptions,"Int",nSize+1)
            }
         else
            {
            nSize:=DllCall("lstrlenA","UInt",pSortOptions)
                ;-- Length of string in bytes.  Size does NOT includes
                ;   terminating null character.
    
            ;-- Get/Return ANSI string
            VarSetCapacity(s_SortOptions,nSize+1,0)
            DllCall("lstrcpynA","Str",s_SortOptions,"UInt",pSortOptions,"Int",nSize+1)
            }

        ;-- AutoTrim
        s_SortOptions=%s_SortOptions%

        ;-- Define/Populate LVITEM Structure
        VarSetCapacity(LVITEM,sizeofLVITEM,0)
        VarSetCapacity(s_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
        NumPut(LVIF_TEXT,LVITEM,0,"UInt")               ;-- mask
        NumPut(s_Column, LVITEM,8,"Int")                ;-- iSubItem
        NumPut(&s_Text,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
            ;-- pszText
        NumPut(MaxTCHARs,LVITEM,(A_PtrSize=8) ? 32:24,"Int")
            ;-- cchTextMax.  Note: This contains the number of TCHARs in the
            ;   buffer pointed to by pszText.
        }

    ;-- Collect text for each item
    Loop 2
        {
        NumPut(p_Item%A_Index%,LVITEM,4,"Int")              ;-- iItem
        SendMessage
            ,% A_IsUnicode ? LVM_GETITEMW:LVM_GETITEMA
            ,0
            ,&LVITEM
            ,,ahk_id %s_hLV%

        VarSetCapacity(s_Text,-1)
        l_Text%A_Index%:=s_Text
        }

    ;-- Raw compare tests
    if (s_SortOptions="" or s_SortOptions="R")
        {
        result:=(l_Text1<l_Text2) ? -1:(l_Text1==l_Text2) ? 0:1
        Return (s_SortOptions="" ? result:-result)
        }

    ;-- More complex compare options...

    ;-- Exact duplicate?
    if (l_Text1==l_Text2)
        Return 0  ;-- 0=No difference

    ;-- Create sort table (2 records) and then sort using s_SortOptions
    l_SortTable:=l_Text1 . "`n" . l_Text2
    Sort l_SortTable,%s_SortOptions%

    ;-- Compare and return
    Loop Parse,l_SortTable,`n,`r
        Return (A_LoopField==l_Text1) ? -1:1
    }

