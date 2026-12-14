using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Runtime.InteropServices;

namespace TraySearch
{
    internal sealed class ScriptTarget
    {
        internal IntPtr Window;
        internal uint ProcessId;
        internal long Started;
        internal string Title, Path;
    }
    internal static class ScriptActions
    {
        static readonly string[] Hosts = { "AutoHotkey", "AutoHotkeyU64", "AutoHotkeyU32", "AutoHotkeyA32", "AutoHotkey64", "AutoHotkey32" };
        static List<ScriptTarget> Read()
        {
            var result = new List<ScriptTarget>();
            Native.EnumWindows(delegate(IntPtr window, IntPtr unused)
            {
                if (Native.ClassName(window) != "AutoHotkey") return true;
                string title = Native.Title(window), path = SearchCore.ScriptPathFromTitle(title);
                if (path.Length == 0) return true;
                uint pid;
                Native.GetWindowThreadProcessId(window, out pid);
                try
                {
                    using (var process = Process.GetProcessById((int)pid))
                    {
                        if (!Hosts.Contains(process.ProcessName, StringComparer.OrdinalIgnoreCase)) return true;
                        result.Add(new ScriptTarget { Window = window, ProcessId = pid, Title = title, Path = path,
                            Started = process.StartTime.ToUniversalTime().Ticks });
                    }
                }
                catch (Exception) { } // Inaccessible processes never get a direct Exit action.
                return true;
            }, IntPtr.Zero);
            return result;
        }
        internal static void Attach(IList<TrayItem> items)
        {
            var scripts = Read();
            var paths = scripts.Select(x => x.Path).ToList();
            foreach (TrayItem item in items)
            {
                if (items.Count(x => string.Equals(x.Name, item.Name, StringComparison.OrdinalIgnoreCase)) != 1) continue;
                int match = SearchCore.UniqueScriptMatch(item.Name, paths);
                if (match >= 0) item.Script = scripts[match];
            }
        }
        internal static string Exit(ScriptTarget target)
        {
            if (target == null) return "This icon could not be matched to a script. Use Menu.";
            var current = Read().Where(x => string.Equals(x.Path, target.Path, StringComparison.OrdinalIgnoreCase)).ToList();
            if (current.Count != 1 || current[0].Window != target.Window || current[0].ProcessId != target.ProcessId ||
                current[0].Started != target.Started || current[0].Title != target.Title)
                return "That script changed or already exited. Reopen the tray and search again.";
            // AutoHotkey v1/v2 resources/resource.h: ID_FILE_EXIT = 65405.
            // This requests a normal exit (including OnExit handlers); it never kills a process.
            if (!Native.PostMessage(target.Window, 0x0111, new IntPtr(65405), IntPtr.Zero))
                return "Windows blocked the Exit request (error " + Marshal.GetLastWin32Error() + "). Use the script's original tray menu.";
            return "";
        }
    }
}
