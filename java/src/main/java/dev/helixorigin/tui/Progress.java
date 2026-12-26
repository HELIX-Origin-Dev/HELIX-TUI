package dev.helixorigin.tui;

/**
 * Pure progress-bar, spinner, and elapsed-time helpers mirroring the Node.js engine.
 */
public final class Progress {
    private static final String[] SPINNER_FRAMES = {"|", "/", "-", "\\"};

    private Progress() {}

    public static double clampPercent(double value) {
        if (Double.isNaN(value) || Double.isInfinite(value)) return 0.0;
        return Math.max(0.0, Math.min(100.0, value));
    }

    public static String spinnerFrame(int tick) {
        return SPINNER_FRAMES[Math.abs(tick) % SPINNER_FRAMES.length];
    }

    public static String formatElapsed(long milliseconds) {
        long totalSec = Math.max(0L, milliseconds / 1000L);
        long h = totalSec / 3600L;
        long m = (totalSec % 3600L) / 60L;
        long s = totalSec % 60L;
        return h > 0 ? String.format("%d:%02d:%02d", h, m, s) : String.format("%02d:%02d", m, s);
    }

    public static String renderProgressBar(Double percent, int width, int tick) {
        int barW = Math.max(6, width);
        if (percent != null && Double.isFinite(percent)) {
            int pct = (int) Math.round(clampPercent(percent));
            int filled = (int) Math.round((pct / 100.0) * barW);
            return "[" + "#".repeat(filled) + "-".repeat(barW - filled) + String.format("] %3d%%", pct);
        }
        int blockW = Math.max(2, barW / 4);
        int span = Math.max(1, barW - blockW);
        int cycle = span * 2;
        int raw = Math.abs(tick) % cycle;
        int pos = raw <= span ? raw : cycle - raw;
        String track = "-".repeat(pos) + "#".repeat(blockW) + "-".repeat(Math.max(0, barW - pos - blockW));
        return "[" + track + "] " + spinnerFrame(tick);
    }
}
