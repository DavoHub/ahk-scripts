using System;
using System.Runtime.InteropServices;
using System.Text;

namespace TraySearch
{
    // The hook is installed only while the native overflow is visible and active.
    // It never writes or transmits key data. UI Automation never runs here.
    internal sealed class KeyboardCapture : IDisposable
    {
        readonly Native.HookProc callback;
        readonly Func<bool> active;
        readonly Func<int, bool, bool, string, bool> handler;
        readonly byte[] state = new byte[256];
        readonly KeyRoutingState routing = new KeyRoutingState();
        IntPtr hook;
        internal KeyboardCapture(Func<bool> isActive, Func<int, bool, bool, string, bool> onKey)
        { active = isActive; handler = onKey; callback = OnHook; }
        internal bool Start()
        {
            if (hook != IntPtr.Zero) return true;
            routing.Clear();
            Native.GetKeyboardState(state);
            // Sample modifiers before entering the hook; the hidden UI thread's
            // keyboard message state can be older than the foreground thread's.
            foreach (int key in new[] { 160, 161, 162, 163, 164, 165, 91, 92 })
                state[key] = (byte)((state[key] & 1) | (Native.GetAsyncKeyState(key) < 0 ? 128 : 0));
            hook = Native.SetWindowsHookEx(13, callback, Native.GetModuleHandle(null), 0);
            return hook != IntPtr.Zero;
        }
        internal void Stop()
        {
            if (hook != IntPtr.Zero) Native.UnhookWindowsHookEx(hook);
            hook = IntPtr.Zero;
            routing.Clear();
        }
        IntPtr OnHook(int code, IntPtr message, IntPtr data)
        {
            if (code < 0) return Native.CallNextHookEx(hook, code, message, data);
            var k = (Native.KeyboardData)Marshal.PtrToStructure(data, typeof(Native.KeyboardData));
            int vk = (int)k.Key;
            if (vk > 255 || (k.Flags & 0x10) != 0) return Native.CallNextHookEx(hook, code, message, data);
            int msg = message.ToInt32();
            bool up = msg == 0x101 || msg == 0x105;
            bool down = msg == 0x100 || msg == 0x104;
            if (!up && !down) return Native.CallNextHookEx(hook, code, message, data);
            bool wasDown = (state[vk] & 128) != 0;
            state[vk] = (byte)((state[vk] & 1) | (down ? 128 : 0));
            if (vk == 20 && down && !wasDown) state[20] ^= 1;
            MergeModifier(16, 160, 161); MergeModifier(17, 162, 163); MergeModifier(18, 164, 165);
            if (up)
            {
                bool swallow = routing.Route(vk, false, false);
                if (swallow) return new IntPtr(1);
                return Native.CallNextHookEx(hook, code, message, data);
            }
            // If this repeat is forwarded, its later release must be forwarded
            // even when an earlier down for the same key was consumed.
            routing.Route(vk, true, false);
            if (!active()) return Native.CallNextHookEx(hook, code, message, data);
            bool ctrl = (state[17] & 128) != 0;
            bool shift = (state[16] & 128) != 0;
            bool alt = (state[18] & 128) != 0;
            bool win = (state[91] & 128) != 0 || (state[92] & 128) != 0;
            if (alt || win) return Native.CallNextHookEx(hook, code, message, data);
            try
            {
                string text = "";
                if (!ctrl && vk >= 32 && vk != 46)
                {
                    uint pid;
                    uint thread = Native.GetWindowThreadProcessId(Native.GetForegroundWindow(), out pid);
                    var buffer = new StringBuilder(16);
                    int length = Native.ToUnicodeEx(k.Key, k.Scan, state, buffer, buffer.Capacity, 4, Native.GetKeyboardLayout(thread));
                    if (length > 0) text = buffer.ToString(0, Math.Min(length, buffer.Length));
                }
                if (handler(vk, ctrl, shift, text)) { routing.Route(vk, true, true); return new IntPtr(1); }
            }
            catch { /* A helper error must not block ordinary keyboard input. */ }
            return Native.CallNextHookEx(hook, code, message, data);
        }
        void MergeModifier(int generic, int left, int right)
        { state[generic] = (byte)(((state[left] | state[right]) & 128) | (state[generic] & 1)); }
        public void Dispose() { Stop(); }
    }
}
