using System;
using System.Threading;
using System.Windows.Forms;

namespace TraySearch
{
    internal static class Program
    {
        const string MutexName = "Local\\TraySearch.Companion.20261020";
        const string StopName = "Local\\TraySearch.Companion.Stop.20261020";
        static void SignalStop()
        {
            try { using (var signal = EventWaitHandle.OpenExisting(StopName)) signal.Set(); }
            catch (WaitHandleCannotBeOpenedException) { }
        }
        [STAThread]
        static void Main(string[] args)
        {
            if (args.Length > 0 && args[0] == "--stop")
            {
                SignalStop();
                return;
            }
            bool restarting = args.Length > 0 && args[0] == "--restart";
            if (restarting) SignalStop();
            bool created;
            using (var mutex = new Mutex(true, MutexName, out created))
            {
                bool acquired = created;
                if (!acquired && restarting)
                {
                    try { acquired = mutex.WaitOne(3000); }
                    catch (AbandonedMutexException) { acquired = true; }
                }
                if (!acquired)
                {
                    MessageBox.Show("Tray Search is already running. If updating, dismiss any old startup message, run Stop.cmd, and then Start.cmd again.", "Tray Search 1.1");
                    return;
                }
                using (var stop = new EventWaitHandle(false, EventResetMode.AutoReset, StopName))
                {
                    Native.EnableDpi();
                    Application.EnableVisualStyles();
                    Application.SetCompatibleTextRenderingDefault(false);
                    try
                    {
                        MessageBox.Show("Tray Search 1.1 is starting.\n\nOpen the hidden-icons arrow and type an app or script name.\n\nClick Menu beside a result for its tray menu.\nMatched AutoHotkey scripts also have an Exit button.\n\nTo stop this helper: click Stop, run Stop.cmd, or press Ctrl+Alt+Shift+Q.", "Tray Search 1.1");
                        using (var overlay = new SearchOverlay(stop)) Application.Run();
                    }
                    catch (Exception error)
                    {
                        MessageBox.Show("Tray Search stopped: " + error.Message + "\n\nYour original Windows tray is unchanged.", "Tray Search");
                    }
                }
                mutex.ReleaseMutex();
            }
        }
    }
}
