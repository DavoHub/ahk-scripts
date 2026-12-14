using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Windows.Automation;

namespace TraySearch
{
    internal sealed class TrayItem
    {
        internal string Name, Identity;
        internal Rectangle Bounds;
        internal ScriptTarget Script;
    }
    internal static class TrayReader
    {
        // Call only from an MTA worker, never from the UI/keyboard-hook thread.
        internal static List<TrayItem> Read(IntPtr popup)
        {
            var items = new List<TrayItem>();
            var root = AutomationElement.FromHandle(popup);
            if (root == null) return items;
            Rectangle outer = Native.Bounds(popup);
            var condition = new OrCondition(
                new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.Button),
                new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.ListItem));
            ReadElements(root.FindAll(TreeScope.Descendants, condition), outer, items);
            var ordered = items.OrderBy(x => x.Bounds.Top).ThenBy(x => x.Bounds.Left).ToList();
            ScriptActions.Attach(ordered);
            return ordered;
        }
        static void ReadElements(AutomationElementCollection elements, Rectangle outer, List<TrayItem> items)
        {
            var positions = new HashSet<string>();
            foreach (AutomationElement element in elements)
            {
                try
                {
                    var info = element.Current;
                    if (info.IsOffscreen) continue;
                    string name = (info.Name ?? "").Trim();
                    if (name.Length == 0) continue;
                    var r = info.BoundingRectangle;
                    if (r.IsEmpty || r.Width < 8 || r.Height < 8 || r.Width > 180 || r.Height > 180) continue;
                    var bounds = Rectangle.FromLTRB((int)r.Left, (int)r.Top, (int)Math.Ceiling(r.Right), (int)Math.Ceiling(r.Bottom));
                    if (!outer.Contains(new Point(bounds.Left + bounds.Width / 2, bounds.Top + bounds.Height / 2))) continue;
                    string position = bounds.Left + ":" + bounds.Top + ":" + bounds.Width + ":" + bounds.Height;
                    if (!positions.Add(position)) continue;
                    string identity = string.Join(".", element.GetRuntimeId().Select(x => x.ToString()).ToArray());
                    items.Add(new TrayItem { Name = name, Identity = identity, Bounds = bounds });
                }
                catch (ElementNotAvailableException) { }
                catch (InvalidOperationException) { }
            }
        }
        internal static void Invoke(IntPtr popup, TrayItem selected, Action prepared)
        {
            var root = AutomationElement.FromHandle(popup);
            if (root == null) throw new InvalidOperationException("The tray is no longer available.");
            var condition = new OrCondition(
                new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.Button),
                new PropertyCondition(AutomationElement.ControlTypeProperty, ControlType.ListItem));
            foreach (AutomationElement element in root.FindAll(TreeScope.Descendants, condition))
            {
                string identity = string.Join(".", element.GetRuntimeId().Select(x => x.ToString()).ToArray());
                if (identity != selected.Identity || (element.Current.Name ?? "").Trim() != selected.Name) continue;
                object pattern;
                if (!element.TryGetCurrentPattern(InvokePattern.Pattern, out pattern))
                    throw new InvalidOperationException("This icon has no Open action. Use Menu.");
                prepared();
                ((InvokePattern)pattern).Invoke();
                return;
            }
            throw new InvalidOperationException("That icon changed. Reopen the tray and search again.");
        }
    }
}
