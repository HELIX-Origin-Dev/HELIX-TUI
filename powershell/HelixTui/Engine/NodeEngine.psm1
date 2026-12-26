# NodeEngine.psm1 — Resolve and install the `@helix-origin-dev/helix-tui-core`
# Node.js engine package from PowerShell 5.1 and 7+.
#
# Prefers the published/installed npm package (local node_modules, then global
# npm root); falls back to the repo checkout ONLY for contributors running from
# source.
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

function Install-HelixTuiNodeEngine {
    [CmdletBinding()]
    param(
        [string]$PackageName = '@helix-origin-dev/helix-tui-core',
        [string]$Registry = 'https://npm.pkg.github.com'
    )

    $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
    if (-not $npmCmd) {
        throw "npm is required to install $PackageName. Install Node.js LTS first."
    }

    & $npmCmd.Source install -g $PackageName "--@helix-origin-dev:registry=$Registry"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to install $PackageName from $Registry (exit $LASTEXITCODE)."
    }
    return (Resolve-HelixTuiNodeEngine -PackageName $PackageName)
}
