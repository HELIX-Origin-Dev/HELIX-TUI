/**
 * Streaming child-process runner for HELIX TUI engines.
 *
 * Splits stdout/stderr on both `\r` and `\n`, strips ANSI escape sequences,
 * extracts progress hints via `parseProgressHint`, and separates pure
 * animated progress lines from real console output.
 */
import { spawn } from 'node:child_process';
import { parseProgressHint } from './progress.mjs';

function cleanLine(text) {
  return String(text ?? '')
    .replace(/\x1b\[[0-9;?]*[ -/]*[@-~]/g, '')
    .replace(/\r/g, '');
}

/**
 * Spawn `command` with argument array `args` and stream output into callbacks.
 * Returns `{ child, cancel }` so callers can abort cleanly with `SIGTERM`.
 */
export function streamCommand({
  command,
  args = [],
  cwd = process.cwd(),
  env = process.env,
  onLine,
  onProgress,
  onClose,
  onError,
}) {
  const child = spawn(command, args, {
    cwd,
    env,
    stdio: ['ignore', 'pipe', 'pipe'],
  });

  let stdoutBuf = '';
  let stderrBuf = '';

  const handleChunk = (chunk, isErr) => {
    const text = chunk.toString('utf8').replace(/\r\n/g, '\n').replace(/\r/g, '\n');
    const combined = (isErr ? stderrBuf : stdoutBuf) + text;
    const parts = combined.split('\n');
    const tail = parts.pop() ?? '';
    if (isErr) stderrBuf = tail;
    else stdoutBuf = tail;

    for (const part of parts) {
      if (!part) continue;
      const hint = parseProgressHint(part);
      if ((hint.percent !== null || hint.step) && typeof onProgress === 'function') {
        onProgress(hint);
      }
      if (!hint.progressOnly && typeof onLine === 'function') {
        onLine(cleanLine(part), { stream: isErr ? 'stderr' : 'stdout' });
      }
    }
  };

  child.stdout?.on('data', (chunk) => handleChunk(chunk, false));
  child.stderr?.on('data', (chunk) => handleChunk(chunk, true));

  child.on('close', (code, signal) => {
    if (stdoutBuf.trim() && typeof onLine === 'function') {
      onLine(cleanLine(stdoutBuf), { stream: 'stdout' });
    }
    if (stderrBuf.trim() && typeof onLine === 'function') {
      onLine(cleanLine(stderrBuf), { stream: 'stderr' });
    }
    onClose?.({ code, signal });
  });

  child.on('error', (err) => {
    onError?.(err);
  });

  return {
    child,
    cancel(signal = 'SIGTERM') {
      try {
        child.kill(signal);
      } catch {
        /* already exited */
      }
    },
  };
}
