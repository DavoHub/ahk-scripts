#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
SetBatchLines -1

#Include C:\Users\YourName\Desktop\Chrome.ahk_v1.2\Chrome.ahk

page := Chrome.GetPageByTitle("New Tab")   ;Title
;page := Chrome.GetPageByTitle("New Tab", "startswith", 2)  ;2nd tab

;page := Chrome.GetPageByURL("https://lms.school.edu/", "startswith")   ;URL
;page := Chrome.GetPageByURL("school", "contains")   ;Contains word school 


if !IsObject(Page) {
	MsgBox, % IsObject(page)  ;1 if successfully got page
	ExitApp
}

page.Call("Page.Navigate", {"url": "https://lms.school.edu/"})
PageInst.WaitForLoad()


;page.Evaluate("alert('Welcome Back Sir');")