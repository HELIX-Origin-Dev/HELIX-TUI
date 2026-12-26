package dev.helixorigin.tui;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;

/**
 * ANSI-aware text helpers for fixed-width TUI panes.
 */
public final class Theme {
    private static final Pattern ANSI = Pattern.compile("\\x1B\\[[0-9;?]*[ -/]*[@-~]");

    private Theme() {}

    public static String stripAnsi(String text) {
        return ANSI.matcher(text == null ? "" : text).replaceAll("");
    }

    public static String fit(String text, int width) {
        int target = Math.max(0, width);
        String clean = stripAnsi(text);
        if (clean.length() == target) return clean;
        if (clean.length() < target) return clean + " ".repeat(target - clean.length());
        return target > 1 ? clean.substring(0, target - 1) + "…" : clean.substring(0, target);
    }

    public static List<String> wrapText(String text, int width) {
        int maxW = Math.max(1, width);
        String clean = stripAnsi(text).trim();
        List<String> lines = new ArrayList<>();
        if (clean.isEmpty()) return lines;

        StringBuilder current = new StringBuilder();
        for (String word : clean.split("\\s+")) {
            if (current.isEmpty()) {
                current.append(word);
            } else if (current.length() + 1 + word.length() <= maxW) {
                current.append(' ').append(word);
            } else {
                lines.add(current.toString());
                current.setLength(0);
                current.append(word);
            }
        }
        if (!current.isEmpty()) lines.add(current.toString());
        return lines;
    }
}
