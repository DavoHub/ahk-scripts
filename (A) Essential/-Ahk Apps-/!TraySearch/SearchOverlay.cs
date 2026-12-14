using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using System.Threading;
using System.Windows.Forms;

namespace TraySearch
{
    internal sealed class SearchOverlay : Form
    {
        readonly System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer();
        readonly KeyboardCapture keyboard;
        readonly EventWaitHandle stopEvent;
        readonly OverlayActionState actionState = new OverlayActionState();
        readonly ToolTip tip = new ToolTip { AutoPopDelay = 10000, InitialDelay = 350, ReshowDelay = 100, ShowAlways = true };
        string tipText = "";
        enum ItemAction { Open, Menu, Exit }
        bool pointerDown, refreshRequested;
        TrayItem pressedItem;
        ItemAction pressedAction;
        Rectangle pressedArea;
        IntPtr popup;
        Rectangle anchor;
        List<TrayItem> items = new List<TrayItem>();
        List<int> matches = new List<int>();
        string query = "", status = "";
        int generation, actionNumber, selection, first, header = 44, row = 36, footer = 28, visibleRows = 6;
        bool reading, suspended, selectAll, menuOpen, stopping, hookFailed;
        float scale = 1;
        Font mainFont, smallFont;
        DateTime opened, actionStarted;

        internal SearchOverlay(EventWaitHandle stop)
        {
            stopEvent = stop;
            Text = "Tray Search 1.1";
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            StartPosition = FormStartPosition.Manual;
            AutoScaleMode = AutoScaleMode.None;
            DoubleBuffered = true;
            BackColor = Color.FromArgb(40, 40, 43);
            SetFonts();
            keyboard = new KeyboardCapture(
                delegate { return Visible && !suspended && !pointerDown && !actionState.Pending && !menuOpen && Native.CanType(popup); }, HandleKey);
            IntPtr unused = Handle;
            Native.RegisterHotKey(Handle, 1, 0x4007, (uint)'Q');
            timer.Interval = 120;
            timer.Tick += delegate { Poll(); };
            timer.Start();
        }
        protected override bool ShowWithoutActivation { get { return true; } }
        protected override CreateParams CreateParams
        {
            get { var cp = base.CreateParams; cp.ExStyle |= 0x08000000 | 0x00000080 | 0x00000008; return cp; }
        }
        protected override void WndProc(ref Message m)
        {
            if (m.Msg == 0x21) { m.Result = new IntPtr(3); return; } // MA_NOACTIVATE
            if (m.Msg == 0x312 && m.WParam.ToInt32() == 1) { Quit(); return; }
            base.WndProc(ref m);
        }
        void SetFonts()
        {
            if (mainFont != null) mainFont.Dispose();
            if (smallFont != null) smallFont.Dispose();
            mainFont = new Font("Segoe UI", 13 * scale, FontStyle.Regular, GraphicsUnit.Pixel);
            smallFont = new Font("Segoe UI", 10 * scale, FontStyle.Regular, GraphicsUnit.Pixel);
            header = (int)(44 * scale); row = (int)(36 * scale); footer = (int)(28 * scale);
        }
        void Poll()
        {
            if (stopping) return;
            if (stopEvent.WaitOne(0)) { Quit(); return; }
            // A click on our no-activate overlay can temporarily dismiss Explorer's popup.
            // Keep the selected target and the panel alive through the complete gesture/action.
            if (pointerDown || actionState.Pending)
            {
                keyboard.Stop();
                if (actionState.HidePanel) Hide();
                if (actionState.Pending)
                {
                    if (actionState.HidePanel && Native.MenuOpen()) actionStarted = DateTime.UtcNow;
                    if ((DateTime.UtcNow - actionStarted).TotalSeconds > 10)
                    {
                        actionNumber++; // Cancel callbacks that have not reached the native action yet.
                        actionState.Finish("Windows did not respond to the request.");
                        status = actionState.Error;
                        MessageBox.Show(status + "\n\nReopen the tray to try again. A request already sent to Windows may still finish.",
                            "Tray Search 1.1", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        if (Native.IsWindow(popup)) { Native.ShowWindowAsync(popup, 4); Native.SetForegroundWindow(popup); }
                        Invalidate();
                    }
                }
                return;
            }
            IntPtr found = Native.FindOverflow();
            if (found == IntPtr.Zero)
            {
                if (popup != IntPtr.Zero) ResetSession(IntPtr.Zero);
                Hide(); keyboard.Stop(); return;
            }
            if (found != popup) ResetSession(found);
            menuOpen = Native.MenuOpen();
            if (suspended || menuOpen || !Native.CanType(popup)) { Hide(); keyboard.Stop(); return; }
            Rectangle current = Native.Bounds(popup);
            bool moved = current != anchor;
            anchor = current;
            // Let Explorer finish creating its accessibility tree/open animation.
            if (!reading && (items.Count == 0 || moved || refreshRequested) && (DateTime.UtcNow - opened).TotalMilliseconds > 180)
                BeginRead();
            LayoutPanel();
            if (!Visible) Show();
            if (!keyboard.Start() && !hookFailed)
            {
                hookFailed = true; Hide();
                MessageBox.Show("Windows could not start Tray Search's typing handler. Close Tray Search and try Start.cmd again.", "Tray Search");
                Quit();
            }
        }
        void ResetSession(IntPtr found)
        {
            generation++;
            keyboard.Stop();
            popup = found;
            anchor = found == IntPtr.Zero ? Rectangle.Empty : Native.Bounds(found);
            query = ""; status = ""; selectAll = false; suspended = false;
            refreshRequested = false;
            items = new List<TrayItem>(); matches = new List<int>();
            selection = first = 0; opened = DateTime.UtcNow;
            if (found != IntPtr.Zero)
            {
                try { scale = Math.Max(1, Native.GetDpiForWindow(found) / 96f); }
                catch (EntryPointNotFoundException) { scale = 1; }
                SetFonts();
            }
        }
        void BeginRead()
        {
            reading = true;
            refreshRequested = false;
            int session = generation;
            IntPtr target = popup;
            status = "Reading icon names...";
            ThreadPool.QueueUserWorkItem(delegate
            {
                List<TrayItem> found = null;
                string problem = "";
                try { found = TrayReader.Read(target); }
                catch { problem = "Windows did not expose icon names. Reopen the tray."; }
                Post(delegate
                {
                    reading = false;
                    if (session != generation || target != popup) return;
                    items = found ?? new List<TrayItem>();
                    status = items.Count == 0 ? (problem.Length > 0 ? problem : "No searchable names exposed by Windows.") : "";
                    // Avoid a provider failure triggering continuous accessibility calls.
                    opened = DateTime.UtcNow.AddSeconds(items.Count == 0 ? 3 : 0);
                    Refilter();
                });
            });
        }
        void Post(Action action)
        {
            if (stopping || IsDisposed || !IsHandleCreated) return;
            try { BeginInvoke(action); } catch (InvalidOperationException) { }
        }
        void Refilter()
        {
            matches = SearchCore.Filter(items.Select(x => x.Name).ToList(), query);
            selection = matches.Count == 0 ? -1 : 0;
            first = 0;
            LayoutPanel(); Invalidate();
        }
        void LayoutPanel()
        {
            if (popup == IntPtr.Zero || anchor.IsEmpty) return;
            var work = Screen.FromRectangle(anchor).WorkingArea;
            visibleRows = Math.Max(1, Math.Min(9, (anchor.Height - footer) / row));
            int height = header;
            int width = Math.Max(anchor.Width, (int)(300 * scale));
            if (query.Length > 0)
            {
                width = Math.Max(width, (int)(480 * scale));
                height += Math.Max(1, Math.Min(matches.Count, visibleRows)) * row + footer;
            }
            Rectangle panel = SearchCore.Place(anchor, work, width, height, header);
            if (Bounds != panel) Bounds = panel;
            Native.SetWindowPos(Handle, new IntPtr(-1), 0, 0, 0, 0, 0x0013);
        }
        bool HandleKey(int key, bool ctrl, bool shift, string text)
        {
            if (ctrl)
            {
                if (key == 65) { selectAll = true; Invalidate(); return true; }
                if (key == 86)
                {
                    Post(delegate
                    {
                        if (!Native.CanType(popup)) return;
                        try { if (Clipboard.ContainsText()) AppendText(Clipboard.GetText()); } catch { }
                    });
                    return true;
                }
                if (key == 8) { query = ""; selectAll = false; Refilter(); return true; }
                return false;
            }
            if (key == 27)
            {
                if (query.Length > 0) { query = ""; selectAll = false; Refilter(); return true; }
                suspended = true; Hide(); return false; // Let Explorer close normally.
            }
            if (key == 8 || key == 46)
            {
                if (selectAll) query = "";
                else if (query.Length > 0) query = query.Substring(0, query.Length - 1);
                selectAll = false; Refilter(); return true;
            }
            if (query.Length > 0 && (key == 38 || key == 40 || key == 9))
            {
                int direction = key == 38 || (key == 9 && shift) ? -1 : 1;
                selection = SearchCore.MoveSelection(selection, direction, matches.Count);
                EnsureSelection(); Invalidate(); return true;
            }
            if (query.Length > 0 && (key == 13 || key == 93 || (key == 121 && shift)))
            {
                ItemAction action = key == 13 ? ItemAction.Open : ItemAction.Menu;
                TrayItem chosen = SelectedItem();
                int session = generation;
                Post(delegate { if (session == generation) ActivateItem(chosen, action); }); return true;
            }
            if (!string.IsNullOrEmpty(text) && !char.IsControl(text[0]))
            { AppendText(text); return true; }
            return false;
        }
        void AppendText(string text)
        {
            query = SearchCore.CleanQuery((selectAll ? "" : query) + text);
            selectAll = false; Refilter();
        }
        void EnsureSelection()
        {
            if (selection < first) first = Math.Max(0, selection);
            if (selection >= first + visibleRows) first = selection - visibleRows + 1;
        }
        TrayItem SelectedItem()
        {
            if (selection < 0 || selection >= matches.Count) return null;
            return items[matches[selection]];
        }
        void ActivateItem(TrayItem selected, ItemAction action)
        {
            if (selected == null || suspended || actionState.Pending || stopping) return;
            IntPtr target = popup;
            int session = generation;
            int request = ++actionNumber;
            actionStarted = DateTime.UtcNow;
            actionState.Begin(); keyboard.Stop();
            status = action == ItemAction.Exit ? "Requesting script exit..." : "Opening " + (action == ItemAction.Menu ? "menu..." : "icon...");
            Invalidate();
            ThreadPool.QueueUserWorkItem(delegate
            {
                string problem = "";
                try
                {
                    if (action == ItemAction.Exit) problem = ScriptActions.Exit(selected.Script);
                    else
                    {
                        if (!Native.IsWindow(target)) throw new InvalidOperationException("The tray closed. Reopen it and search again.");
                        if (!Native.IsWindowVisible(target)) Native.ShowWindowAsync(target, 4);
                        Native.SetForegroundWindow(target);
                        for (int retry = 0; retry < 25 && !Native.IsWindowVisible(target); retry++) Thread.Sleep(20);
                        if (!Native.IsWindowVisible(target)) throw new InvalidOperationException("Windows could not reopen the tray. Open the arrow and try again.");
                        Action prepared = delegate
                        {
                            Invoke(new Action(delegate
                            {
                                if (stopping || session != generation || request != actionNumber || !actionState.Pending) throw new OperationCanceledException();
                                actionState.Prepared();
                                keyboard.Stop(); Hide();
                                Native.SetForegroundWindow(target);
                            }));
                        };
                        if (action == ItemAction.Menu) NativeContextMenu.Open(target, selected, prepared);
                        else TrayReader.Invoke(target, selected, prepared);
                    }
                }
                catch (Exception error) { problem = error.GetBaseException().Message; }
                Post(delegate
                {
                    // Finish on every path; foreground changes must never leave a suspended panel.
                    if (request != actionNumber || session != generation || stopping) return;
                    actionState.Finish(problem);
                    status = problem.Length > 0 ? problem : (action == ItemAction.Exit ? "Exit requested." : "");
                    if (problem.Length > 0)
                    {
                        MessageBox.Show("Could not " + (action == ItemAction.Exit ? "exit the script" : "open the " + (action == ItemAction.Menu ? "menu" : "icon")) +
                            ".\n\n" + problem, "Tray Search 1.1", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    }
                    if ((action == ItemAction.Exit || problem.Length > 0) && Native.IsWindow(target))
                    {
                        Native.ShowWindowAsync(target, 4); Native.SetForegroundWindow(target);
                        opened = DateTime.UtcNow; refreshRequested = true;
                    }
                    Invalidate();
                    Poll();
                });
            });
        }
        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            var g = e.Graphics;
            using (var pen = new Pen(Color.FromArgb(95, 95, 100))) g.DrawRectangle(pen, 0, 0, Width - 1, Height - 1);
            int pad = (int)(12 * scale), stopWidth = (int)(43 * scale);
            var field = new Rectangle(pad, 0, Width - pad * 2 - stopWidth, header);
            string heading = query.Length == 0 ? "Type to search tray icons..." : query;
            if (selectAll && query.Length > 0)
                using (var brush = new SolidBrush(Color.FromArgb(39, 80, 125))) g.FillRectangle(brush, field);
            DrawText(g, heading, mainFont, field, query.Length == 0 ? Color.Silver : Color.White);
            DrawText(g, "Stop", smallFont, new Rectangle(Width - stopWidth, 0, stopWidth - 5, header), Color.Silver);
            if (query.Length == 0) return;
            using (var pen = new Pen(Color.FromArgb(70, 70, 75))) g.DrawLine(pen, 1, header, Width - 2, header);
            if (matches.Count == 0)
            {
                DrawText(g, reading ? "Reading icon names..." : (status.Length > 0 ? status : "No matching tray icons"),
                    smallFont, new Rectangle(pad, header, Width - 2 * pad, row), Color.Silver);
            }
            for (int offset = 0; offset < visibleRows && first + offset < matches.Count; offset++)
            {
                int index = first + offset;
                Rectangle line = new Rectangle(4, header + offset * row + 2, Width - 8, row - 3);
                if (index == selection)
                    using (var brush = new SolidBrush(Color.FromArgb(63, 81, 105))) g.FillRectangle(brush, line);
                TrayItem item = items[matches[index]];
                Rectangle menu = MenuButton(offset), exit = ExitButton(offset);
                DrawText(g, item.Name.Replace('\n', ' ').Replace('\r', ' '), mainFont,
                    new Rectangle(pad, line.Top, Math.Max(1, menu.Left - pad - 8), line.Height), Color.WhiteSmoke);
                DrawButton(g, "Menu", menu, false);
                if (item.Script != null) DrawButton(g, "Exit", exit, true);
            }
            string hint = status.Length > 0 ? status : matches.Count + " matches   Enter: open   Shift+F10: menu   v1.1";
            DrawText(g, hint, smallFont, new Rectangle(pad, Height - footer, Width - 2 * pad, footer), Color.Silver);
        }
        Rectangle MenuButton(int offset)
        { return new Rectangle(Width - (int)(111 * scale), header + offset * row + (int)(5 * scale), (int)(53 * scale), row - (int)(10 * scale)); }
        Rectangle ExitButton(int offset)
        { return new Rectangle(Width - (int)(53 * scale), header + offset * row + (int)(5 * scale), (int)(44 * scale), row - (int)(10 * scale)); }
        void DrawButton(Graphics g, string text, Rectangle area, bool exit)
        {
            using (var brush = new SolidBrush(actionState.Pending ? Color.FromArgb(55, 55, 59) :
                (exit ? Color.FromArgb(110, 53, 53) : Color.FromArgb(76, 76, 83)))) g.FillRectangle(brush, area);
            TextRenderer.DrawText(g, text, smallFont, area, actionState.Pending ? Color.Gray : Color.WhiteSmoke,
                TextFormatFlags.NoPrefix | TextFormatFlags.SingleLine | TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
        }
        static void DrawText(Graphics g, string text, Font font, Rectangle rect, Color color)
        {
            TextRenderer.DrawText(g, text, font, rect, color,
                TextFormatFlags.NoPrefix | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.VerticalCenter);
        }
        protected override void OnMouseMove(MouseEventArgs e)
        {
            base.OnMouseMove(e);
            if (pointerDown || actionState.Pending) return;
            int index = first + (e.Y - header) / row;
            string description = "";
            if (query.Length > 0 && e.Y >= header && e.Y < Height - footer && index < matches.Count)
            {
                if (selection != index) { selection = index; Invalidate(); }
                TrayItem item = items[matches[index]];
                description = item.Name;
                if (item.Script != null && ExitButton(index - first).Contains(e.Location))
                    description = "Exit this matched AutoHotkey script:\n" + item.Script.Path;
            }
            if (description != tipText) { tipText = description; tip.SetToolTip(this, description); }
        }
        protected override void OnMouseDown(MouseEventArgs e)
        {
            base.OnMouseDown(e);
            if (e.Button != MouseButtons.Left && e.Button != MouseButtons.Right) return;
            if (actionState.Pending && !(e.Y < header && e.X > Width - 43 * scale)) return;
            pointerDown = true; Capture = true; keyboard.Stop();
            tip.Hide(this);
            pressedItem = null;
            int stopLeft = Width - (int)(43 * scale);
            pressedArea = e.X > stopLeft ? new Rectangle(stopLeft, 0, Width - stopLeft, header) : new Rectangle(0, 0, stopLeft, header);
            int offset = (e.Y - header) / row, index = first + offset;
            if (query.Length > 0 && e.Y >= header && e.Y < Height - footer && index >= 0 && index < matches.Count)
            {
                selection = index;
                pressedItem = items[matches[index]];
                pressedAction = e.Button == MouseButtons.Right ? ItemAction.Menu : ItemAction.Open;
                pressedArea = new Rectangle(0, header + offset * row, Width, row);
                if (e.Button == MouseButtons.Left && MenuButton(offset).Contains(e.Location))
                { pressedAction = ItemAction.Menu; pressedArea = MenuButton(offset); }
                else if (e.Button == MouseButtons.Left && pressedItem.Script != null && ExitButton(offset).Contains(e.Location))
                { pressedAction = ItemAction.Exit; pressedArea = ExitButton(offset); }
                else if (e.Button == MouseButtons.Left)
                    pressedArea = new Rectangle(0, header + offset * row, MenuButton(offset).Left, row);
                Invalidate();
            }
        }
        protected override void OnMouseUp(MouseEventArgs e)
        {
            bool valid = pointerDown && pressedArea.Contains(e.Location);
            TrayItem chosen = pressedItem;
            ItemAction action = pressedAction;
            pointerDown = false; pressedItem = null; Capture = false;
            base.OnMouseUp(e);
            if (!valid) return;
            if (chosen != null) ActivateItem(chosen, action);
            else if (e.Y < header)
            {
                if (e.X > Width - 43 * scale && e.Button == MouseButtons.Left) Quit();
                else if (!actionState.Pending) { selectAll = query.Length > 0; Invalidate(); }
            }
        }
        protected override void OnMouseCaptureChanged(EventArgs e)
        {
            base.OnMouseCaptureChanged(e);
            if (!Capture) { pointerDown = false; pressedItem = null; }
        }
        protected override void OnMouseWheel(MouseEventArgs e)
        {
            base.OnMouseWheel(e);
            if (query.Length == 0 || pointerDown || actionState.Pending) return;
            first = Math.Max(0, Math.Min(Math.Max(0, matches.Count - visibleRows), first - Math.Sign(e.Delta) * 3));
            selection = Math.Max(first, Math.Min(first + visibleRows - 1, selection)); Invalidate();
        }
        internal void Quit()
        {
            if (stopping) return;
            stopping = true; generation++;
            timer.Stop(); keyboard.Stop(); Hide();
            Native.UnregisterHotKey(Handle, 1);
            Application.ExitThread();
        }
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                stopping = true; timer.Dispose(); keyboard.Dispose(); tip.Dispose();
                Native.UnregisterHotKey(Handle, 1);
                mainFont.Dispose(); smallFont.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
