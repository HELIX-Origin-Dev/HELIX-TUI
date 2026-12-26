namespace HelixTui;

/// <summary>
/// Semantic key event decoded from raw terminal escape sequences.
/// </summary>
public readonly struct KeyEvent
{
    public KeyEvent(string type, string? value = null)
    {
        Type = type;
        Value = value;
    }

    public string Type { get; }
    public string? Value { get; }
}

/// <summary>
/// Pure terminal escape-sequence decoder mirroring <c>node/src/keys.mjs</c>.
/// </summary>
public static class Keys
{
    private static readonly (string Sequence, KeyEvent Event)[] Sequences =
    [
        ("\x1B[A", new KeyEvent("up")),
        ("\x1B[B", new KeyEvent("down")),
        ("\x1B[C", new KeyEvent("right")),
        ("\x1B[D", new KeyEvent("left")),
        ("\x1B[5~", new KeyEvent("pageup")),
        ("\x1B[6~", new KeyEvent("pagedown")),
        ("\x1B[H", new KeyEvent("home")),
        ("\x1B[F", new KeyEvent("end")),
        ("\x1B[1~", new KeyEvent("home")),
        ("\x1B[4~", new KeyEvent("end")),
        ("\x1B[3~", new KeyEvent("delete")),
        ("\x1BOA", new KeyEvent("up")),
        ("\x1BOB", new KeyEvent("down")),
        ("\x1BOC", new KeyEvent("right")),
        ("\x1BOD", new KeyEvent("left")),
    ];

    public static (IReadOnlyList<KeyEvent> Events, string Remaining) DecodeKeys(string buffer, bool final = false)
    {
        var events = new List<KeyEvent>();
        var rest = buffer ?? string.Empty;

        while (rest.Length > 0)
        {
            var matched = false;
            foreach (var (seq, ev) in Sequences)
            {
                if (rest.StartsWith(seq, StringComparison.Ordinal))
                {
                    events.Add(ev);
                    rest = rest.Substring(seq.Length);
                    matched = true;
                    break;
                }
            }
            if (matched) continue;

            var ch = rest[0];
            if (ch == '\x1B')
            {
                var isPrefix = Sequences.Any(s => s.Sequence.StartsWith(rest, StringComparison.Ordinal));
                if (isPrefix && !final) break;
                events.Add(new KeyEvent("escape"));
                rest = rest.Substring(1);
                continue;
            }

            KeyEvent? simple = ch switch
            {
                '\r' or '\n' => new KeyEvent("enter"),
                '\t' => new KeyEvent("tab"),
                '\x7F' or '\b' => new KeyEvent("backspace"),
                '\x03' or '\x04' => new KeyEvent("ctrl-c"),
                _ => null,
            };

            if (simple.HasValue)
            {
                events.Add(simple.Value);
            }
            else if (ch >= ' ')
            {
                events.Add(new KeyEvent("char", ch.ToString()));
            }
            rest = rest.Substring(1);
        }

        return (events, rest);
    }
}
