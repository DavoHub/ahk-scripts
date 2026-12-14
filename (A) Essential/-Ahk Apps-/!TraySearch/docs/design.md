# Tray Search 1.1 design

A nonactivating search overlay follows the existing Windows hidden-icons popup.
It searches accessibility names while leaving Explorer's original grid available
when the query is empty. No shell injection, registry changes or network traffic.

The former hide-then-synthetic-click action could return on a foreground change
without ever clearing its suspended flag. It also relied on a coordinate hit-test
through a popup that could disappear when the overlay was clicked.

Version 1.1 holds the selection across the complete mouse gesture. Menu resolves
the original accessibility runtime ID and name, hides only once the native target
is prepared, and calls IUIAutomationElement3.ShowContextMenu. Open uses the matched
InvokePattern. An operation token rejects stale callbacks. All outcomes clear the
action state; errors are displayed. A ten-second watchdog bounds UI waiting, and
native UI Automation has explicit connection/transaction timeouts. A native call
already in progress cannot be cancelled; the timeout dialog states that caveat.

For interpreted AutoHotkey scripts, Exit is available only after an unambiguous
exact filename or full-path match. It rechecks window handle, process ID, start
time, path and title, then posts WM_COMMAND / ID_FILE_EXIT (65405). This is normal
exit through AutoHotkey's own command handler, so OnExit may veto it. No force kill.
The full matched path appears on hover. Filename matching is a heuristic and does
not establish the tray icon's actual owner when custom tooltips are used.

UI Automation and process enumeration run on background workers. The typing hook
is active only when the overflow is visible and foreground, and not during an
action. Start.cmd requests the old helper's stop event before starting version 1.1.

Remaining limitation: a real Windows Explorer session is unavailable here. Build,
core regression tests, and SDK/AutoHotkey source review cannot validate real menu
behavior, COM marshalling at runtime, elevation boundaries or focus transitions.
