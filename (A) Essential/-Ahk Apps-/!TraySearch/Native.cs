using System;
using System.Collections.Generic;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Text;

namespace TraySearch
{
    internal static class Native
    {
        internal delegate IntPtr HookProc(int code, IntPtr message, IntPtr data);
        internal delegate bool EnumProc(IntPtr hwnd, IntPtr parameter);
        [StructLayout(LayoutKind.Sequential)] internal struct Rect { public int Left, Top, Right, Bottom; }
        [StructLayout(LayoutKind.Sequential)] internal struct KeyboardData
        { public uint Key, Scan, Flags, Time; public UIntPtr Extra; }
        [StructLayout(LayoutKind.Sequential)] internal struct MouseInput
        { public int X, Y; public uint Data, Flags, Time; public UIntPtr Extra; }
        [StructLayout(LayoutKind.Sequential)] internal struct KeyboardInput
        { public ushort Key, Scan; public uint Flags, Time; public UIntPtr Extra; }
        [StructLayout(LayoutKind.Explicit)] internal struct InputUnion
        { [FieldOffset(0)] public MouseInput Mouse; [FieldOffset(0)] public KeyboardInput Keyboard; }
        [StructLayout(LayoutKind.Sequential)] internal struct Input
        { public uint Type; public InputUnion Data; }

        [DllImport("user32.dll")] internal static extern bool EnumWindows(EnumProc callback, IntPtr parameter);
        [DllImport("user32.dll", CharSet=CharSet.Unicode)] internal static extern int GetClassName(IntPtr hwnd, StringBuilder text, int max);
        [DllImport("user32.dll", CharSet=CharSet.Unicode)] internal static extern int GetWindowText(IntPtr hwnd, StringBuilder text, int max);
        [DllImport("user32.dll", SetLastError=true)] internal static extern bool PostMessage(IntPtr hwnd, uint message, IntPtr wparam, IntPtr lparam);
        [DllImport("user32.dll")] internal static extern bool ShowWindowAsync(IntPtr hwnd, int command);
        [DllImport("user32.dll")] internal static extern bool SetForegroundWindow(IntPtr hwnd);
        [DllImport("user32.dll")] internal static extern bool IsWindowVisible(IntPtr hwnd);
        [DllImport("user32.dll")] internal static extern bool IsWindow(IntPtr hwnd);
        [DllImport("user32.dll")] internal static extern bool GetWindowRect(IntPtr hwnd, out Rect rect);
        [DllImport("user32.dll")] internal static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] internal static extern IntPtr WindowFromPoint(Point point);
        [DllImport("user32.dll")] internal static extern IntPtr GetAncestor(IntPtr hwnd, uint flags);
        [DllImport("user32.dll")] internal static extern bool IsChild(IntPtr parent, IntPtr child);
        [DllImport("user32.dll")] internal static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);
        [DllImport("user32.dll")] internal static extern bool SetWindowPos(IntPtr hwnd, IntPtr after, int x, int y, int w, int h, uint flags);
        [DllImport("user32.dll", SetLastError=true)] internal static extern IntPtr SetWindowsHookEx(int kind, HookProc callback, IntPtr module, uint thread);
        [DllImport("user32.dll")] internal static extern bool UnhookWindowsHookEx(IntPtr hook);
        [DllImport("user32.dll")] internal static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr message, IntPtr data);
        [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] internal static extern IntPtr GetModuleHandle(string name);
        [DllImport("user32.dll")] internal static extern bool GetKeyboardState(byte[] state);
        [DllImport("user32.dll")] internal static extern short GetAsyncKeyState(int key);
        [DllImport("user32.dll")] internal static extern IntPtr GetKeyboardLayout(uint thread);
        [DllImport("user32.dll", CharSet=CharSet.Unicode)] internal static extern int ToUnicodeEx(uint key, uint scan, byte[] state, StringBuilder text, int max, uint flags, IntPtr layout);
        [DllImport("user32.dll", SetLastError=true)] internal static extern uint SendInput(uint count, Input[] input, int size);
        [DllImport("user32.dll")] internal static extern int GetSystemMetrics(int index);
        [DllImport("user32.dll")] internal static extern bool RegisterHotKey(IntPtr hwnd, int id, uint modifiers, uint key);
        [DllImport("user32.dll")] internal static extern bool UnregisterHotKey(IntPtr hwnd, int id);
        [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr context);
        [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")] internal static extern uint GetDpiForWindow(IntPtr hwnd);

        internal static void EnableDpi()
        {
            try { if (SetProcessDpiAwarenessContext(new IntPtr(-4))) return; } catch (EntryPointNotFoundException) { }
            SetProcessDPIAware();
        }
        internal static string ClassName(IntPtr hwnd)
        { var s = new StringBuilder(256); GetClassName(hwnd, s, s.Capacity); return s.ToString(); }
        internal static string Title(IntPtr hwnd)
        { var s = new StringBuilder(32768); GetWindowText(hwnd, s, s.Capacity); return s.ToString(); }
        internal static Rectangle Bounds(IntPtr hwnd)
        {
            Rect r; if (!GetWindowRect(hwnd, out r)) return Rectangle.Empty;
            return Rectangle.FromLTRB(r.Left, r.Top, r.Right, r.Bottom);
        }
        internal static IntPtr FindOverflow()
        {
            IntPtr found = IntPtr.Zero;
            EnumWindows(delegate(IntPtr hwnd, IntPtr unused)
            {
                if (!IsWindowVisible(hwnd)) return true;
                string name = ClassName(hwnd);
                if (name != "TopLevelWindowForOverflowXamlIsland" && name != "NotifyIconOverflowWindow") return true;
                Rectangle bounds = Bounds(hwnd);
                if (bounds.Width < 16 || bounds.Height < 16) return true;
                found = hwnd; return false;
            }, IntPtr.Zero);
            return found;
        }
        internal static bool CanType(IntPtr popup)
        {
            if (popup == IntPtr.Zero || !IsWindowVisible(popup)) return false;
            IntPtr foreground = GetForegroundWindow();
            if (foreground == popup || IsChild(popup, foreground)) return true;
            string name = ClassName(foreground);
            if (name != "Shell_TrayWnd" && name != "Shell_SecondaryTrayWnd") return false;
            uint first, second;
            GetWindowThreadProcessId(popup, out first); GetWindowThreadProcessId(foreground, out second);
            return first == second;
        }
        internal static bool MenuOpen()
        {
            bool found = false;
            EnumWindows(delegate(IntPtr hwnd, IntPtr unused)
            {
                if (IsWindowVisible(hwnd) && ClassName(hwnd) == "#32768") { found = true; return false; }
                return true;
            }, IntPtr.Zero);
            return found;
        }
        internal static bool Click(Point location, bool right)
        {
            int left = GetSystemMetrics(76), top = GetSystemMetrics(77);
            int width = GetSystemMetrics(78), height = GetSystemMetrics(79);
            if (width <= 1 || height <= 1) return false;
            var inputs = new Input[3];
            inputs[0].Data.Mouse.X = (int)Math.Round((location.X - left) * 65535.0 / (width - 1));
            inputs[0].Data.Mouse.Y = (int)Math.Round((location.Y - top) * 65535.0 / (height - 1));
            inputs[0].Data.Mouse.Flags = 0x8000 | 0x4000 | 0x0001;
            inputs[1].Data.Mouse.Flags = right ? 0x0008u : 0x0002u;
            inputs[2].Data.Mouse.Flags = right ? 0x0010u : 0x0004u;
            return SendInput(3, inputs, Marshal.SizeOf(typeof(Input))) == 3;
        }
        internal static void Escape()
        {
            var inputs = new Input[2];
            inputs[0].Type = inputs[1].Type = 1;
            inputs[0].Data.Keyboard.Key = inputs[1].Data.Keyboard.Key = 27;
            inputs[1].Data.Keyboard.Flags = 2;
            SendInput(2, inputs, Marshal.SizeOf(typeof(Input)));
        }
    }
}
