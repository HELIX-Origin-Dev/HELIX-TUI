#!/usr/bin/env node
/**
 * Minimal CLI entry point for `@helix-origin-dev/helix-tui`.
 * The package itself is a reusable TUI engine library — this CLI provides
 * version/info diagnostics and confirms the installed engine path.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const pkgPath = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', 'package.json');
const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));
const arg = process.argv[2] || '--help';

switch (arg) {
  case '--version':
  case '-v':
    console.log(pkg.version);
    break;
  case '--info':
    console.log(
      JSON.stringify(
        {
          name: pkg.name,
          version: pkg.version,
          entry: path.resolve(path.dirname(pkgPath), 'src', 'index.mjs'),
          node: process.version,
        },
        null,
        2
      )
    );
    break;
  default:
    console.log(
      `${pkg.name} ${pkg.version}\n` +
        'Reusable HELIX three-pane TUI engine package.\n\n' +
        'Usage:\n' +
        '  helix-tui --version   Print engine version\n' +
        '  helix-tui --info      Print JSON path & runtime info\n' +
        '  helix-tui --help      Show this help text\n'
    );
}
