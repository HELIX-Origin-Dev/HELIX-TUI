package dev.helixorigin.tui;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * Pure terminal escape-sequence decoder mirroring {@code node/src/keys.mjs}.
 */
public final class Keys {
    public record KeyEvent(String type, String value) {
        public KeyEvent(String type) { this(type, null); }
    }

    public record DecodeResult(List<KeyEvent> events, String rest) {}

    private static final List<Map.Entry<String, KeyEvent>> SEQUENCES = List.of(
        Map.entry("\u001B[A", new KeyEvent("up")),
        Map.entry("\u001B[B", new KeyEvent("down")),
        Map.entry("\u001B[C", new KeyEvent("right")),
        Map.entry("\u001B[D", new KeyEvent("left")),
        Map.entry("\u001B[5~", new KeyEvent("pageup")),
        Map.entry("\u001B[6~", new KeyEvent("pagedown")),
        Map.entry("\u001B[H", new KeyEvent("home")),
        Map.entry("\u001B[F", new KeyEvent("end")),
        Map.entry("\u001B[1~", new KeyEvent("home")),
        Map.entry("\u001B[4~", new KeyEvent("end")),
        Map.entry("\u001B[3~", new KeyEvent("delete")),
        Map.entry("\u001BOA", new KeyEvent("up")),
        Map.entry("\u001BOB", new KeyEvent("down")),
        Map.entry("\u001BOC", new KeyEvent("right")),
        Map.entry("\u001BOD", new KeyEvent("left"))
    );

    private Keys() {}

    public static DecodeResult decodeKeys(String buffer, boolean isFinal) {
        List<KeyEvent> events = new ArrayList<>();
        String rest = buffer == null ? "" : buffer;

        while (!rest.isEmpty()) {
            boolean matched = false;
            for (var entry : SEQUENCES) {
                if (rest.startsWith(entry.getKey())) {
                    events.add(entry.getValue());
                    rest = rest.substring(entry.getKey().length());
                    matched = true;
                    break;
                }
            }
            if (matched) continue;

            char ch = rest.charAt(0);
            if (ch == '\u001B') {
                String current = rest;
                boolean isPrefix = SEQUENCES.stream().anyMatch(e -> e.getKey().startsWith(current));
                if (isPrefix && !isFinal) break;
                events.add(new KeyEvent("escape"));
                rest = rest.substring(1);
                continue;
            }

            switch (ch) {
                case '\r', '\n' -> events.add(new KeyEvent("enter"));
                case '\t' -> events.add(new KeyEvent("tab"));
                case '\u007F', '\b' -> events.add(new KeyEvent("backspace"));
                case '\u0003', '\u0004' -> events.add(new KeyEvent("ctrl-c"));
                default -> {
                    if (ch >= ' ') events.add(new KeyEvent("char", String.valueOf(ch)));
                }
            }
            rest = rest.substring(1);
        }

        return new DecodeResult(events, rest);
    }
}
