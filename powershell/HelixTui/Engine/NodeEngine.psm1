# NodeEngine.psm1 — Resolve the `@helix-origin-dev/helix-tui-core`
# Node.js engine from PowerShell 5.1 and 7+.
#
# Resolution is local-only (no registry installs): a locally installed
# copy (consumer node_modules, then the global npm root) or the repo
# checkout when running from source. There is deliberately no
# install-from-registry path in this module.
Set-StrictMode -Version Latest

function Resolve-HelixTuiNodeEngine {
    [CmdletBinding()]
    param(
        [string]$PackageName = '@helix-origin-dev/helix-tui-core'
    )

    $candidates = @(
        (Join-Path (Get-Location).Path "node_modules/$PackageName/src/index.mjs")
    )

    $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
    if ($npmCmd) {
        try {
            $globalRoot = (& $npmCmd.Source root -g 2>$null | Select-Object -First 1)
            if ($globalRoot) {
                $candidates += (Join-Path $globalRoot.Trim() "$PackageName/src/index.mjs")
            }
        } catch {
            # Ignore global root probe failure and continue checking fallbacks.
        }
    }

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    # Contributor source fallback (when running inside the repo checkout).
    $repoFallback = Join-Path $PSScriptRoot '..\..\..\node\src\index.mjs'
    if (Test-Path -LiteralPath $repoFallback -PathType Leaf) {
        return (Resolve-Path -LiteralPath $repoFallback).Path
    }

    return $null
}

