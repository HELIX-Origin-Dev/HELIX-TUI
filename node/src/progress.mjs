/**
 * Pure progress-bar, spinner, and elapsed-time helpers for HELIX TUI engines.
 * Zero I/O — safe to unit-test headlessly across any runtime.
 */

export const SPINNER_FRAMES = ['|', '/', '-', '\\'];

/** Clamp a numeric percentage into `[0, 100]`. */
export function clampPercent(pct) {
  if (!Number.isFinite(pct)) return 0;
  return Math.max(0, Math.min(100, pct));
}

/** Return the active ASCII spinner frame for a tick counter. */
export function spinnerFrame(tick = 0, frames = SPINNER_FRAMES) {
  const list = Array.isArray(frames) && frames.length > 0 ? frames : SPINNER_FRAMES;
  return list[Math.abs(Math.trunc(tick)) % list.length];
}

/** Format milliseconds as `MM:SS` (or `H:MM:SS` when >= 1 hour). */
export function formatElapsed(ms) {
  const totalSec = Math.max(0, Math.floor((Number(ms) || 0) / 1000));
  const h = Math.floor(totalSec / 3600);
  const m = Math.floor((totalSec % 3600) / 60);
  const s = totalSec % 60;
  const mm = String(m).padStart(2, '0');
  const ss = String(s).padStart(2, '0');
  return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
}

/**
 * Render a determinate progress bar when `percent` is a finite number, or a
 * bouncing indeterminate bar + spinner when `percent` is null/undefined.
 */
export function renderProgressBar({
  percent = null,
  width = 20,
  tick = 0,
  fillChar = '#',
  emptyChar = '-',
} = {}) {
  const barW = Math.max(6, Math.trunc(width) || 20);
  if (percent !== null && percent !== undefined && Number.isFinite(percent)) {
    const pct = Math.round(clampPercent(percent));
    const filled = Math.round((pct / 100) * barW);
    return `[${fillChar.repeat(filled)}${emptyChar.repeat(barW - filled)}] ${String(pct).padStart(3, ' ')}%`;
  }
  const blockW = Math.max(2, Math.floor(barW / 4));
  const span = Math.max(1, barW - blockW);
  const cycle = span * 2;
  const raw = Math.abs(Math.trunc(tick)) % cycle;
  const pos = raw <= span ? raw : cycle - raw;
  const track =
    emptyChar.repeat(pos) +
    fillChar.repeat(blockW) +
    emptyChar.repeat(Math.max(0, barW - pos - blockW));
  return `[${track}] ${spinnerFrame(tick)}`;
}

/**
 * Extract optional percentage (`0..100`) and short step label from a single
 * line of build/CLI output (Cargo, npm, Taurifier, etc.).
 */
export function parseProgressHint(rawLine) {
  const clean = String(rawLine ?? '')
    .replace(/\x1b\[[0-9;?]*[ -/]*[@-~]/g, '')
    .trim();
  if (!clean) return { percent: null, step: '', progressOnly: false };

  let percent = null;
  const pctMatch = clean.match(/(\d{1,3}(?:\.\d+)?)\s*%/);
  if (pctMatch) {
    const val = Number.parseFloat(pctMatch[1]);
    if (val >= 0 && val <= 100) percent = val;
  }

  let step = '';
  const verbMatch = clean.match(/^(Compiling|Checking|Finished|Bundling|Building|Running)\s+(.{1,48})/);
  if (verbMatch) {
    step = `${verbMatch[1]} ${verbMatch[2]}`.trim();
  } else if (clean.includes('Building with Tauri')) {
    step = 'Building with Tauri (compiling + bundling)';
  }

  const progressOnly =
    /^\s*[\[(]?[█░▓▒#=-]{4,}[\])]?/.test(clean) && clean.includes('Building with Tauri');

  return { percent, step, progressOnly };
}
