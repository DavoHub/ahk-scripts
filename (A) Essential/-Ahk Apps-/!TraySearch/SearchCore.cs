using System;
using System.Collections.Generic;
using System.Drawing;
using System.Text;

namespace TraySearch
{
    internal static class SearchCore
    {
        internal static bool Matches(string name, string query)
        {
            foreach (string word in (query ?? "").Split((char[])null, StringSplitOptions.RemoveEmptyEntries))
                if ((name ?? "").IndexOf(word, StringComparison.OrdinalIgnoreCase) < 0) return false;
            return true;
        }
        internal static List<int> Filter(IList<string> names, string query)
        {
            var result = new List<int>();
            for (int i = 0; i < names.Count; i++) if (Matches(names[i], query)) result.Add(i);
            return result;
        }
        internal static int MoveSelection(int current, int delta, int count)
        {
            if (count == 0) return -1;
            return ((Math.Max(0, current) + delta) % count + count) % count;
        }
        internal static string CleanQuery(string text)
        {
            var value = new StringBuilder();
            foreach (char c in text ?? "")
            {
                if (value.Length >= 256) break;
                if (!char.IsControl(c)) value.Append(c);
                else if (char.IsWhiteSpace(c) && value.Length > 0 && value[value.Length - 1] != ' ')
                    value.Append(' ');
            }
            return value.ToString();
        }
        internal static Rectangle Place(Rectangle popup, Rectangle work, int width, int height, int header)
        {
            width = Math.Min(Math.Max(1, width), work.Width);
            height = Math.Min(Math.Max(1, height), work.Height);
            int x = Math.Max(work.Left, Math.Min(popup.Right - width, work.Right - width));
            int y = Math.Max(work.Top, Math.Min(popup.Top - header, work.Bottom - height));
            return new Rectangle(x, y, width, height);
        }
        internal static bool CanClick(Rectangle snapshot, Rectangle current, Point point)
        { return !snapshot.IsEmpty && snapshot == current && current.Contains(point); }
        internal static string ScriptPathFromTitle(string title)
        {
            int split = (title ?? "").LastIndexOf(" - AutoHotkey v", StringComparison.OrdinalIgnoreCase);
            if (split < 1) return "";
            string path = title.Substring(0, split).Trim();
            return path.EndsWith(".ahk", StringComparison.OrdinalIgnoreCase) ? path : "";
        }
        internal static bool ScriptNameMatches(string name, string path)
        {
            name = (name ?? "").Trim(); path = (path ?? "").Trim();
            if (name.Length == 0 || path.Length == 0) return false;
            if (string.Equals(name, path, StringComparison.OrdinalIgnoreCase)) return true;
            if (name.IndexOf('\\') >= 0 || name.IndexOf('/') >= 0) return false;
            int split = Math.Max(path.LastIndexOf('\\'), path.LastIndexOf('/'));
            return string.Equals(name, path.Substring(split + 1), StringComparison.OrdinalIgnoreCase);
        }
        internal static int UniqueScriptMatch(string name, IList<string> paths)
        {
            int found = -1;
            for (int i = 0; i < paths.Count; i++)
            {
                if (!ScriptNameMatches(name, paths[i])) continue;
                if (found >= 0) return -1;
                found = i;
            }
            return found;
        }
    }
    internal sealed class OverlayActionState
    {
        internal bool Pending { get; private set; }
        internal bool HidePanel { get; private set; }
        internal string Error { get; private set; }
        internal void Begin() { Pending = true; HidePanel = false; Error = ""; }
        internal void Prepared() { if (Pending) HidePanel = true; }
        internal void Finish(string error) { Pending = false; HidePanel = false; Error = error ?? ""; }
    }
    internal sealed class KeyRoutingState
    {
        readonly bool[] consumed = new bool[256];
        internal void Clear() { Array.Clear(consumed, 0, consumed.Length); }
        internal bool Route(int key, bool down, bool handled)
        {
            if (key < 0 || key >= consumed.Length) return false;
            if (down) { consumed[key] = handled; return handled; }
            bool result = consumed[key]; consumed[key] = false; return result;
        }
    }
}
