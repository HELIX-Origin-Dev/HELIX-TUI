using System.Text.RegularExpressions;

namespace HelixTui;

/// <summary>
/// ANSI-aware text helpers for fixed-width TUI panes.
/// </summary>
public static class Theme
{
    private static readonly Regex AnsiRegex = new(@"\x1B\[[0-9;?]*[ -/]*[@-~]", RegexOptions.Compiled);

    public static string StripAnsi(string? text) =>
        AnsiRegex.Replace(text ?? string.Empty, string.Empty);

    public static string Fit(string? text, int width)
    {
        var target = Math.Max(0, width);
        var clean = StripAnsi(text);
        if (clean.Length == target) return clean;
        if (clean.Length < target) return clean + new string(' ', target - clean.Length);
        return target > 1 ? clean.Substring(0, target - 1) + "…" : clean.Substring(0, target);
    }

    public static IReadOnlyList<string> WrapText(string? text, int width)
    {
        var maxW = Math.Max(1, width);
        var clean = StripAnsi(text).Trim();
        if (clean.Length == 0) return [];

        var lines = new List<string>();
        var current = string.Empty;
        foreach (var word in clean.Split([' ', '\t'], StringSplitOptions.RemoveEmptyEntries))
        {
            if (current.Length == 0)
            {
                current = word;
            }
            else if (current.Length + 1 + word.Length <= maxW)
            {
                current = $"{current} {word}";
            }
            else
            {
                lines.Add(current);
                current = word;
            }
        }
        if (current.Length > 0) lines.Add(current);
        return lines;
    }
}
