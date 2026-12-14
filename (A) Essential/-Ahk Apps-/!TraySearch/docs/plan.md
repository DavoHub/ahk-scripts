# Tray Search 1.1 repair record

User report: requesting a result menu hides the helper without opening the menu.

1. Trace the old synthetic-click and suspension paths; check native UI Automation
   context-menu support and AutoHotkey's standard Exit command against source.
2. Add visible Menu/Exit buttons, target revalidation, native menu invocation,
   explicit action completion/failure, and a bounded wait with stale-token guards.
3. Compile for .NET Framework 4.8/C# 5, run core regression checks, obtain focused
   independent review, and update the existing downloadable ZIP.

Reviewed risk areas: COM ABI slots/signatures, action/pointer lifecycle, identity
matching, exit scope and inability to verify Windows behavior on this host.
Runtime Windows integration is still unverified and documented in README.txt.
