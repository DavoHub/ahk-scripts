using System;
using System.Collections.Generic;
using System.Drawing;
using TraySearch;

class CoreTests
{
    static int count;
    static void Check(bool result, string label)
    {
        if (!result) throw new Exception("FAIL: " + label);
        count++;
    }
    static void Main()
    {
        var names = new List<string> { "C:\\Scripts\\DimScreen.ahk", "Spotify", "same", "same" };
        Check(SearchCore.Matches(names[0], "dim"), "case insensitive filename");
        Check(SearchCore.Matches(names[0], "screen ahk"), "all search words");
        Check(!SearchCore.Matches(names[0], "screen spotify"), "missing word");
        Check(SearchCore.Matches(names[0], ".ahk"), "literal punctuation");
        Check(SearchCore.Matches(names[0], "  \t "), "empty query");
        Check(SearchCore.Filter(names, "same").Count == 2, "duplicate icons retained");
        Check(SearchCore.Filter(names, "xyz").Count == 0, "no matches");
        Check(SearchCore.MoveSelection(0, -1, 3) == 2, "up wraps");
        Check(SearchCore.MoveSelection(2, 1, 3) == 0, "down wraps");
        Check(SearchCore.MoveSelection(0, 1, 0) == -1, "empty selection");
        Check(SearchCore.CleanQuery("a\r\nb\tc\0") == "a b c", "control characters sanitized");
        Check(SearchCore.CleanQuery(new string('x', 400)).Length == 256, "query bounded");
        var work = new Rectangle(-1920, 0, 1920, 1040);
        var popup = new Rectangle(-250, 500, 210, 300);
        var panel = SearchCore.Place(popup, work, 360, 344, 44);
        Check(work.Contains(panel), "negative monitor coordinates");
        Check(panel.Right == popup.Right, "right edge attached");
        var small = new Rectangle(0, 0, 220, 180);
        panel = SearchCore.Place(new Rectangle(0, 5, 210, 160), small, 360, 500, 44);
        Check(small.Contains(panel), "small monitor stays in bounds");
        var routing = new KeyRoutingState();
        Check(routing.Route(65, true, true), "search consumes letter down");
        Check(!routing.Route(65, true, false), "repeated letter passes after focus change");
        Check(!routing.Route(65, false, false), "forwarded repeat retains its key up");
        Check(routing.Route(66, true, true), "second search letter consumed");
        Check(routing.Route(66, false, false), "consumed letter release swallowed");
        Check(!routing.Route(67, false, false), "unseen release passed");
        Check(!SearchCore.CanClick(new Rectangle(100,100,200,200), new Rectangle(120,100,200,200), new Point(150,150)), "moved overlapping popup rejected");
        Check(SearchCore.CanClick(new Rectangle(100,100,200,200), new Rectangle(100,100,200,200), new Point(150,150)), "stable popup accepted");
        Check(!SearchCore.CanClick(new Rectangle(100,100,200,200), new Rectangle(100,100,200,200), new Point(50,50)), "outside click rejected");
        var action = new OverlayActionState();
        action.Begin();
        Check(action.Pending && !action.HidePanel, "menu lookup keeps search visible");
        action.Prepared();
        Check(action.HidePanel, "validated native menu can hide search");
        action.Finish("Native menu failed");
        Check(!action.Pending && !action.HidePanel && action.Error.Length > 0, "native failure restores search with error");
        action.Begin(); action.Finish("");
        Check(!action.Pending && !action.HidePanel && action.Error.Length == 0, "successful request does not leave permanent suspension");
        Check(SearchCore.ScriptPathFromTitle(@"C:\Scripts\DimScreen.ahk - AutoHotkey v1.1.37.02") == @"C:\Scripts\DimScreen.ahk", "extract exact script path");
        Check(SearchCore.ScriptPathFromTitle("Browser - AutoHotkey fake") == "", "reject unrelated window title");
        Check(SearchCore.ScriptNameMatches("DimScreen.ahk", @"C:\Scripts\DimScreen.ahk"), "match exact script filename");
        Check(!SearchCore.ScriptNameMatches("DimScreen", @"C:\Scripts\DimScreen.ahk"), "never infer script from partial label");
        Check(!SearchCore.ScriptNameMatches(@"C:\Other\DimScreen.ahk", @"C:\Scripts\DimScreen.ahk"), "different full paths remain distinct");
        Check(SearchCore.UniqueScriptMatch("same.ahk", new[] { @"C:\a\same.ahk", @"C:\b\same.ahk" }) == -1, "ambiguous script name cannot exit either process");
        Check(SearchCore.UniqueScriptMatch(@"C:\a\same.ahk", new[] { @"C:\a\same.ahk", @"C:\b\same.ahk" }) == 0, "exact full path resolves duplicate basenames");
        Console.WriteLine("PASS: " + count + " core behavior checks");
    }
}
