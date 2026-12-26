using System.Text.RegularExpressions;

namespace HelixTui;

/// <summary>
/// Pure progress-bar, spinner, and elapsed-time helpers mirroring the Node.js engine.
/// </summary>
public static class Progress
{
    public static readonly string[] SpinnerFrames = ["|", "/", "-", "\\"];

    private static readonly Regex AnsiRegex = new(@"\x1B\[[0-9;?]*[ -/]*[@-~]", RegexOptions.Compiled);
    private static readonly Regex PercentRegex = new(@"(\d{1,3}(?:\.\d+)?)\s*%", RegexOptions.Compiled);
    private static readonly Regex StepRegex = new(@"^(Compiling|Checking|Finished|Bundling|Building|Running)\s+(.{1,48})", RegexOptions.Compiled);
    private static readonly Regex FrameBarRegex = new(@"^\s*[\[(]?[█░▓▒#=-]{4,}[\])]?", RegexOptions.Compiled);

    public static double ClampPercent(double value) =>
        double.IsNaN(value) || double.IsInfinity(value) ? 0 : Math.Max(0, Math.Min(100, value));

    public static string SpinnerFrame(int tick = 0, IReadOnlyList<string>? frames = null)
    {
        var list = frames is { Count: > 0 } ? frames : SpinnerFrames;
        var idx = Math.Abs(tick) % list.Count;
        return list[idx];
    }

    public static string FormatElapsed(long milliseconds)
    {
        var totalSec = Math.Max(0, milliseconds / 1000);
        var h = totalSec / 3600;
        var m = (totalSec % 3600) / 60;
        var s = totalSec % 60;
        return h > 0 ? $"{h}:{m:00}:{s:00}" : $"{m:00}:{s:00}";
    }

    public static string RenderProgressBar(
        double? percent = null,
        int width = 20,
        int tick = 0,
        char fillChar = '#',
        char emptyChar = '-')
    {
        var barW = Math.Max(6, width);
        if (percent.HasValue && !double.IsNaN(percent.Value) && !double.IsInfinity(percent.Value))
        {
            var pct = (int)Math.Round(ClampPercent(percent.Value));
            var filled = (int)Math.Round((pct / 100.0) * barW);
            return $"[{new string(fillChar, filled)}{new string(emptyChar, barW - filled)}] {pct,3}%";
        }

        var blockW = Math.Max(2, barW / 4);
        var span = Math.Max(1, barW - blockW);
        var cycle = span * 2;
        var raw = Math.Abs(tick) % cycle;
        var pos = raw <= span ? raw : cycle - raw;
        var track =
            new string(emptyChar, pos) +
            new string(fillChar, blockW) +
            new string(emptyChar, Math.Max(0, barW - pos - blockW));
        return $"[{track}] {SpinnerFrame(tick)}";
    }

    public static (double? Percent, string Step, bool ProgressOnly) ParseProgressHint(string? rawLine)
    {
        var clean = AnsiRegex.Replace(rawLine ?? string.Empty, string.Empty).Trim();
        if (clean.Length == 0) return (null, string.Empty, false);

        double? percent = null;
        var pm = PercentRegex.Match(clean);
        if (pm.Success && double.TryParse(pm.Groups[1].Value, out var parsed) && parsed >= 0 && parsed <= 100)
        {
            percent = parsed;
        }

        var step = string.Empty;
        var sm = StepRegex.Match(clean);
        if (sm.Success)
        {
            step = $"{sm.Groups[1].Value} {sm.Groups[2].Value}".Trim();
        }
        else if (clean.IndexOf("Building with Tauri", StringComparison.Ordinal) >= 0)
        {
            step = "Building with Tauri (compiling + bundling)";
        }

        var progressOnly = FrameBarRegex.IsMatch(clean) &&
                           clean.IndexOf("Building with Tauri", StringComparison.Ordinal) >= 0;
        return (percent, step, progressOnly);
    }
}
