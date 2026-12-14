using System;
using System.Linq;
using System.Runtime.InteropServices;

namespace TraySearch
{
    internal static class NativeContextMenu
    {
        [DllImport("ole32.dll")] static extern int CoInitializeEx(IntPtr reserved, uint flags);
        [DllImport("ole32.dll")] static extern void CoUninitialize();
        [DllImport("ole32.dll")] static extern int CoCreateInstance(ref Guid clsid, IntPtr outer, uint context, ref Guid iid, out IntPtr instance);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int GetHandleElement(IntPtr self, IntPtr hwnd, out IntPtr result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int GetPointer(IntPtr self, out IntPtr result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int FindAll(IntPtr self, int scope, IntPtr condition, out IntPtr result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int GetLength(IntPtr self, out int result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int GetElement(IntPtr self, int index, out IntPtr result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int RuntimeId(IntPtr self,
            [MarshalAs(UnmanagedType.SafeArray, SafeArraySubType = VarEnum.VT_I4)] out int[] result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int GetProperty(IntPtr self, int property,
            [MarshalAs(UnmanagedType.Struct)] out object result);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int NoArguments(IntPtr self);
        [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int PutTimeout(IntPtr self, uint milliseconds);

        static T Method<T>(IntPtr instance, int slot) where T : class
        {
            if (instance == IntPtr.Zero) throw new InvalidOperationException("Windows did not return an accessibility target.");
            IntPtr address = Marshal.ReadIntPtr(Marshal.ReadIntPtr(instance), slot * IntPtr.Size);
            return (T)(object)Marshal.GetDelegateForFunctionPointer(address, typeof(T));
        }
        static void Check(int result) { if (result < 0) Marshal.ThrowExceptionForHR(result); }
        static void Release(IntPtr value) { if (value != IntPtr.Zero) Marshal.Release(value); }

        // Windows SDK UIAutomationClient.idl, IUnknown-based vtable slots:
        // IUIAutomation: ElementFromHandle 6, CreateTrueCondition 21.
        // Element: GetRuntimeId 4, FindAll 6, GetCurrentPropertyValue 10.
        // Element3: ShowContextMenu 91 (3 + 82 base + 6 Element2 methods).
        // https://learn.microsoft.com/windows/win32/api/uiautomationclient/nf-uiautomationclient-iuiautomationelement3-showcontextmenu
        // Run only on an MTA worker. All native references are local and released.
        internal static void Open(IntPtr popup, TrayItem selected, Action prepared)
        {
            IntPtr client = IntPtr.Zero, root = IntPtr.Zero, condition = IntPtr.Zero, array = IntPtr.Zero;
            Check(CoInitializeEx(IntPtr.Zero, 0));
            try
            {
                var clsid = new Guid("e22ad333-b25f-460c-83d0-0581107395c9");
                var iid = new Guid("30cbe57d-d9d0-452a-ab13-7ac5ac4825ee");
                Check(CoCreateInstance(ref clsid, IntPtr.Zero, 1, ref iid, out client));
                var timeoutsId = new Guid("34723aff-0c9d-49d0-9896-7ab52df8cd8a");
                IntPtr timeouts;
                Check(Marshal.QueryInterface(client, ref timeoutsId, out timeouts));
                try
                {
                    Check(Method<PutTimeout>(timeouts, 61)(timeouts, 2000));
                    Check(Method<PutTimeout>(timeouts, 63)(timeouts, 5000));
                }
                finally { Release(timeouts); }
                Check(Method<GetHandleElement>(client, 6)(client, popup, out root));
                Check(Method<GetPointer>(client, 21)(client, out condition));
                Check(Method<FindAll>(root, 6)(root, 4, condition, out array));
                int length;
                Check(Method<GetLength>(array, 3)(array, out length));
                if (length < 0 || length > 4096) throw new InvalidOperationException("Windows returned an unexpected tray layout.");
                for (int i = 0; i < length; i++)
                {
                    IntPtr element = IntPtr.Zero, element3 = IntPtr.Zero;
                    try
                    {
                        Check(Method<GetElement>(array, 4)(array, i, out element));
                        int[] id;
                        Check(Method<RuntimeId>(element, 4)(element, out id));
                        if (id == null || string.Join(".", id.Select(x => x.ToString()).ToArray()) != selected.Identity) continue;
                        object value;
                        Check(Method<GetProperty>(element, 10)(element, 30005, out value));
                        if (((value as string) ?? "").Trim() != selected.Name) continue;
                        var element3Id = new Guid("8471df34-aee0-4a01-a7de-7db9af12c296");
                        Check(Marshal.QueryInterface(element, ref element3Id, out element3));
                        prepared();
                        Check(Method<NoArguments>(element3, 91)(element3));
                        return;
                    }
                    finally { Release(element3); Release(element); }
                }
                throw new InvalidOperationException("That icon changed. Reopen the tray and search again.");
            }
            finally { Release(array); Release(condition); Release(root); Release(client); CoUninitialize(); }
        }
    }
}
