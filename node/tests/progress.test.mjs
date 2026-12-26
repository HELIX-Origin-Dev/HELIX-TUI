import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import {
  clampPercent,
  formatElapsed,
  parseProgressHint,
  renderProgressBar,
  spinnerFrame,
} from '../src/progress.mjs';

describe('progress helpers', () => {
  it('clamps percentages into [0, 100]', () => {
    assert.equal(clampPercent(-5), 0);
    assert.equal(clampPercent(42), 42);
    assert.equal(clampPercent(150), 100);
    assert.equal(clampPercent(Number.NaN), 0);
  });

  it('formats elapsed milliseconds cleanly', () => {
    assert.equal(formatElapsed(0), '00:00');
    assert.equal(formatElapsed(65_000), '01:05');
    assert.equal(formatElapsed(3_661_000), '1:01:01');
  });

  it('renders determinate and indeterminate progress bars', () => {
    assert.equal(renderProgressBar({ percent: 50, width: 10 }), '[#####-----]  50%');
    assert.equal(renderProgressBar({ percent: 100, width: 10 }), '[##########] 100%');
    const ind = renderProgressBar({ percent: null, width: 10, tick: 1 });
    assert.match(ind, /^\[[-#]{10}\] \/$/);
  });

  it('cycles spinner frames deterministically', () => {
    assert.equal(spinnerFrame(0), '|');
    assert.equal(spinnerFrame(1), '/');
    assert.equal(spinnerFrame(4), '|');
  });

  it('parses percent, step label, and progress-only Tauri frames', () => {
    assert.deepEqual(parseProgressHint('Compiling app v1.0.0'), {
      percent: null,
      step: 'Compiling app v1.0.0',
      progressOnly: false,
    });
    assert.deepEqual(parseProgressHint('Downloading 75%'), {
      percent: 75,
      step: '',
      progressOnly: false,
    });
    const frame = parseProgressHint('[#####-----] 12:34 Building with Tauri (compiling + bundling)');
    assert.equal(frame.progressOnly, true);
    assert.equal(frame.step, 'Building with Tauri (compiling + bundling)');
  });
});
