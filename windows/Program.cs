using System.Diagnostics;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;

namespace RamMusk;

// Windows tray twin of the Mac menu bar app. Same gigabyte formatting,
// same idle bands, same eight status lines, same X draft.
static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new TrayApp());
    }
}

sealed class TrayApp : ApplicationContext
{
    readonly NotifyIcon _tray;
    readonly Bitmap _iconBitmap;
    readonly ToolStripMenuItem _total = Info("Total    -");
    readonly ToolStripMenuItem _used = Info("Used     -");
    readonly ToolStripMenuItem _unused = Info("Unused   -");
    readonly ToolStripMenuItem _quip = Info("Checking how much RAM is sitting this one out.");
    readonly ToolStripMenuItem _report = new("Report to Elon");
    readonly System.Windows.Forms.Timer _timer = new() { Interval = 5000 };
    Snapshot? _snapshot;
    int _tick;

    public TrayApp()
    {
        _iconBitmap = RocketBitmap();
        _tray = new NotifyIcon
        {
            Icon = Icon.FromHandle(_iconBitmap.GetHicon()),
            Visible = true,
            Text = Copy.Tooltip(null),
            ContextMenuStrip = BuildMenu(),
        };
        _report.Click += (_, _) => Report();

        Sample();
        _timer.Tick += (_, _) => Sample();
        _timer.Start();
    }

    ContextMenuStrip BuildMenu()
    {
        var menu = new ContextMenuStrip();
        menu.Items.AddRange(new ToolStripItem[]
        {
            _total,
            _used,
            _unused,
            new ToolStripSeparator(),
            _quip,
            new ToolStripSeparator(),
            _report,
            new ToolStripMenuItem("Quit", null, (_, _) => ExitThread()),
        });
        return menu;
    }

    void Sample()
    {
        if (Memory.TryRead(out var snapshot))
        {
            _snapshot = snapshot;
            var lines = Copy.Lines(snapshot.Unused, snapshot.Total);
            _quip.Text = lines[Copy.Index(_tick, lines.Length)];
            _total.Text = "Total    " + Copy.FormatGigabytes(snapshot.Total);
            _used.Text = "Used     " + Copy.FormatGigabytes(snapshot.Used);
            _unused.Text = "Unused   " + Copy.FormatGigabytes(snapshot.Unused)
                + " (" + Copy.FormatPercent(snapshot.Unused, snapshot.Total) + ")";
            _tray.Text = Copy.Tooltip(snapshot.Unused);
            _report.Enabled = true;
            _tick++;
        }
        else if (_snapshot is null)
        {
            _quip.Text = "Memory stats are unavailable right now.";
            _report.Enabled = false;
        }
    }

    void Report()
    {
        if (_snapshot is not Snapshot snapshot)
        {
            return;
        }

        // Opens a draft. The user posts it; this app does not.
        var url = "https://x.com/intent/post?text=" + Uri.EscapeDataString(Copy.Draft(snapshot.Unused));
        Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
    }

    protected override void ExitThreadCore()
    {
        _timer.Stop();
        _timer.Dispose();
        _tray.Visible = false;
        _tray.Dispose();
        _iconBitmap.Dispose();
        base.ExitThreadCore();
    }

    static ToolStripMenuItem Info(string text) => new(text) { Enabled = false };

    static Bitmap RocketBitmap()
    {
        var bmp = new Bitmap(32, 32);
        using var g = Graphics.FromImage(bmp);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.Clear(Color.Transparent);
        using var flame = new SolidBrush(Color.FromArgb(255, 140, 40));
        using var body = new SolidBrush(Color.FromArgb(245, 245, 248));
        using var nose = new SolidBrush(Color.FromArgb(220, 48, 40));
        using var window = new SolidBrush(Color.FromArgb(55, 130, 210));
        using var outline = new Pen(Color.FromArgb(40, 40, 45), 1.4f);
        g.FillPolygon(flame, new[] { new Point(16, 30), new Point(10, 21), new Point(22, 21) });
        g.FillEllipse(body, 10, 6, 12, 18);
        g.DrawEllipse(outline, 10, 6, 12, 18);
        g.FillPolygon(nose, new[] { new Point(16, 2), new Point(22, 11), new Point(10, 11) });
        g.FillEllipse(window, 13, 12, 6, 6);
        return bmp;
    }
}

static class Memory
{
    public static bool TryRead(out Snapshot snapshot)
    {
        var status = new MemoryStatusEx { dwLength = (uint)Marshal.SizeOf<MemoryStatusEx>() };
        if (!GlobalMemoryStatusEx(ref status) || status.ullTotalPhys == 0)
        {
            snapshot = default;
            return false;
        }

        // ullAvailPhys is Task Manager's Available figure: free plus standby.
        var unused = Math.Min(status.ullAvailPhys, status.ullTotalPhys);
        snapshot = new Snapshot(status.ullTotalPhys, unused);
        return true;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool GlobalMemoryStatusEx(ref MemoryStatusEx lpBuffer);
}

struct Snapshot
{
    public Snapshot(ulong total, ulong unused)
    {
        Total = total;
        Unused = unused;
    }

    public ulong Total { get; }
    public ulong Unused { get; }
    public ulong Used => Total - Unused;
}

[StructLayout(LayoutKind.Sequential)]
struct MemoryStatusEx
{
    public uint dwLength;
    public uint dwMemoryLoad;
    public ulong ullTotalPhys;
    public ulong ullAvailPhys;
    public ulong ullTotalPageFile;
    public ulong ullAvailPageFile;
    public ulong ullTotalVirtual;
    public ulong ullAvailVirtual;
    public ulong ullAvailExtendedVirtual;
}

static class Copy
{
    const ulong BytesPerGrokBot = 100_000_000_000_000;

    public static string FormatGigabytes(ulong bytes)
    {
        var whole = bytes / 1_000_000_000;
        var remainder = bytes % 1_000_000_000;
        var tenths = remainder / 100_000_000;
        if (remainder % 100_000_000 >= 50_000_000)
        {
            tenths++;
        }

        if (tenths == 10)
        {
            return $"{whole + 1}.0 GB";
        }

        return $"{whole}.{tenths} GB";
    }

    public static string FormatPercent(ulong part, ulong total)
    {
        if (total == 0)
        {
            return "0%";
        }

        var percent = Math.Min((part * 100 + total / 2) / total, 100);
        return $"{percent}%";
    }

    public static string FormatGrokBots(ulong unusedBytes)
    {
        var whole = unusedBytes / BytesPerGrokBot;
        var remainder = unusedBytes % BytesPerGrokBot;
        var frac = (remainder * 10_000 + BytesPerGrokBot / 2) / BytesPerGrokBot;
        if (frac >= 10_000)
        {
            whole++;
            frac = 0;
        }

        return $"{whole}.{frac:D4}";
    }

    public static string Tooltip(ulong? unusedBytes)
    {
        var text = unusedBytes is ulong unused ? $"🚀 {FormatGigabytes(unused)} idle" : "🚀 …";
        return text.Length <= 63 ? text : text[..63];
    }

    public static string Draft(ulong unusedBytes)
    {
        var amount = FormatGigabytes(unusedBytes);
        return $"@elonmusk I have {amount} of unused RAM. Grok Bot costs seemed unsustainable, so it's yours. #ramMusk";
    }

    public static string[] Lines(ulong unused, ulong total)
    {
        var offer = $"Elon could run {FormatGrokBots(unused)} Grok Bots on this";
        if (total > 0 && unused * 2 >= total)
        {
            return
            [
                offer,
                "This RAM is unsustainably idle",
                "Available, unbilled, and sitting in a personal computer",
                "Free memory, and nothing on the invoice",
            ];
        }

        if (total > 0 && unused * 5 >= total)
        {
            return
            [
                offer,
                "A modest pile of unused RAM. The offer is proportionate.",
                "Idle enough to report. Not idle enough to reorganize the planet.",
            ];
        }

        return
        [
            offer,
            "Almost fully in use. The remainder is still yours.",
            "Very little unused. Grok Bot will have to share.",
        ];
    }

    public static int Index(int tick, int count)
    {
        var index = tick % count;
        return index < 0 ? index + count : index;
    }
}
