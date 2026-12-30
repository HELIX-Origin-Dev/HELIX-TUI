# `@helix-origin-dev/helix-tui-core`

<p align="center">
  <img src="https://raw.githubusercontent.com/HELIX-Origin-Dev/HELIX-TUI/main/.github/branding/banners/readme-banner-1280x320-dark.png" alt="HELIX TUI Banner" width="100%" />
</p>

<p>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-TUI/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/HELIX-TUI/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-TUI/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

**HELIX TUI Core** — dynamic, layout-agnostic terminal UI engine for Node.js, built so apps and shell scripts can compose any TUI layout (wizards, 2-pane browsers, dashboards, custom grids, or 3-pane consoles) with exact ANSI/Unicode layout, live streaming console panes, determinate/indeterminate progress bars, key decoding, and clean terminal lifecycle handling.

- **Docs & source:** [github.com/HELIX-Origin-Dev/HELIX-TUI](https://github.com/HELIX-Origin-Dev/HELIX-TUI)
- **Changelog:** [CHANGELOG.md](https://github.com/HELIX-Origin-Dev/HELIX-TUI/blob/main/CHANGELOG.md)

## Install

There is no registry distribution: this package is consumed from a checkout of the HELIX-TUI repository. The PowerShell and Bash engines resolve it locally (consumer `node_modules`, a local/global install built from the checkout via `npm pack`, or the in-tree `node/` sources when running from source).

## Exports

- **Lifecycle:** `runThreePaneApp`
- **Frame & layout:** `renderThreePane`, `paneLayout`, `paneBox`, `boxTop`, `boxBottom`, `barRow`, `kvRow`
- **State:** `createTuiState`, `appendOutput`, `scrollOutput`, `moveCursor`, `setCursor`, `setBusy`, `setFlash`, `setPrompt`, `promptEdit`
- **Progress & streaming:** `renderProgressBar`, `spinnerFrame`, `formatElapsed`, `parseProgressHint`, `streamCommand`
- **Input & theme:** `decodeKeys`, `G`, `S`, `GLYPHS`, `resolveGlyphs`, `paint`, `fit`, `row`, `rowPadded`, `visible`, `wrapText`

## CLI

```bash
helix-tui --version
helix-tui --info
```
