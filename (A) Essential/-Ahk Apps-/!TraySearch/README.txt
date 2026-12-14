TRAY SEARCH 1.1 - Windows helper

UPDATE / START
1. Extract the entire new ZIP to a new folder.
2. Double-click Start.cmd. It asks the old helper to stop and starts this copy.
3. Dismiss the Tray Search 1.1 startup message.
4. Open the normal hidden-icons arrow and type a name, for example .ahk.
5. Click Menu beside a result. Matched AutoHotkey scripts also have Exit.
If the old copy does not stop, dismiss its startup dialog, run Stop.cmd, then
Start.cmd again. This does not stop your other programs or scripts.

WHAT CHANGED
Menu uses Windows' native IUIAutomationElement3.ShowContextMenu method.
The old coordinate-based simulated right-click has been replaced.
The panel stays visible during target lookup. Failure restores its action state
and displays an error. A stalled action reports a timeout after 10 seconds;
an operation token prevents late callbacks from hiding a newer search.
Exit requests a normal AutoHotkey script exit through its existing main window.
It does not depend on Explorer opening a context menu.

CONTROLS
Type: search names, case-insensitively. All words must match.
Up/Down or Tab/Shift+Tab: select a result.
Enter or left-click the name: request the icon's accessibility Open action.
Menu, right-click, or Shift+F10: request the original icon's context menu.
Exit: request normal exit of the matched AutoHotkey script.
Hover Exit to see the full path of the script that will receive the request.
Scroll: browse additional results.
Backspace: delete a character. Ctrl+Backspace: clear the search.
Ctrl+A, then type: replace the search. Ctrl+V: paste a search.
Esc: clear search; Esc again lets Windows close its popup.

EXIT MATCHING
Exit is offered only for a unique exact filename/full-path match between a tray
name and an identifiable AutoHotkey main window. Ambiguous duplicate names,
custom window titles and compiled scripts do not get a direct Exit button.
The matching window, process ID, process start time, path and title are checked
again immediately before sending AutoHotkey's standard File > Exit command.
Matching names is not proof of icon ownership: a custom tooltip can name a
different script. Check the full path shown when hovering Exit.
This is a normal exit request, not a forced process kill. A script's OnExit
handler may cancel it. Windows may block messages to an elevated script.
For other tray apps, use Menu and choose that app's Quit/Exit command.

STOPPING THE HELPER
Click Stop on the search strip, double-click Stop.cmd, or press Ctrl+Alt+Shift+Q.
Delete the extracted folder after stopping to remove it.
There is no automatic startup installation.

LIMITS
This build has compiled and passed the included core tests. Actual Windows
Explorer interaction has not been tested in this Linux build environment.
The tests do not establish that a particular Windows build exposes tray menus.
If an action fails, its error dialog now reports what failed.
A timed-out request already handed to Windows can still finish later.

Target: standard Windows 11 hidden-icons popup, with legacy Windows 10 popup
detection also included. Custom shell replacements are not verified.
The search strip is an attached overlay, not an internal Explorer control.
Without a query the original icon grid stays visible.
Only icons in the currently open hidden-icons popup are searched, using names
exposed by Windows accessibility. Custom tooltips may obscure script filenames.
Distinct icons with duplicate names are retained. Native actions recheck both
the icon's accessibility identity and its name before acting.
An icon may not implement an accessibility Open action; use Menu in that case.
IME/dead-key composition is not implemented; paste such names with Ctrl+V.

TECHNICAL DETAILS
Portable C# 5 / .NET Framework 4.8 executable and source are included.
No extra packages or administrator access are required on typical Windows 10/11.
No network requests, registry changes, Explorer patches, or code injection.
The keyboard hook is enabled only while the tray popup is active; it stops while
an action is pending. Search text is held in memory. No key logs are saved.
UI Automation runs on background workers, away from the GUI/typing hook.
Build.cmd rebuilds the executable with Windows' .NET Framework compiler.
Test.cmd runs the core behavior checks. See VERIFICATION.txt for exact scope.

WINDOWS MANUAL CHECK (not performed here)
Open tray, search a script, and click Menu. Confirm the script's native menu.
Close the menu, reopen search and repeat, including right-click and Shift+F10.
For a disposable uniquely named script, hover Exit to check its path, then click
Exit and verify that script stops. Verify another running script stays running.
Try duplicate filenames in separate folders: neither ambiguous icon gets Exit.
Try repeated opening/closing, Explorer restart and multiple monitor DPI scales.
Confirm normal typing in other apps and that Stop.cmd ends only this helper.

API REFERENCES
Microsoft: IUIAutomationElement3.ShowContextMenu / IUIAutomation2 timeouts
https://learn.microsoft.com/windows/win32/api/uiautomationclient/nf-uiautomationclient-iuiautomationelement3-showcontextmenu
AutoHotkey v1/v2: resources/resource.h, ID_FILE_EXIT (65405)
https://github.com/AutoHotkey/AutoHotkey/blob/v1.1/source/resources/resource.h
https://github.com/AutoHotkey/AutoHotkey/blob/master/source/resources/resource.h
