# Builds M3 from the T3 Code source. M3 is made for the default version; another may not build.
param([string]$Tag = 'v0.1.19-nightly.20261231.7098')
$ErrorActionPreference = 'Stop'
function Invoke-Step([scriptblock]$Step) {
  & $Step
  if ($LASTEXITCODE -ne 0) { throw "Failed: $Step" }
}
$root = $PSScriptRoot
$source = Join-Path $root 'source'
if (Test-Path $source) { throw "Delete or move $source first." }
Invoke-Step { git clone --depth 1 --branch $Tag -c core.autocrlf=false -c core.longpaths=true https://github.com/pingdotgg/t3code.git $source }
Set-Location $source
Invoke-Step { git apply (Join-Path $root 'm3.patch') }
$pnpm = (Get-Content 'package.json' -Raw | ConvertFrom-Json).packageManager -replace '\+.*$'
Copy-Item (Join-Path $root 'icons\*') 'apps\web\public' -Force
Invoke-Step { npx -y $pnpm install --frozen-lockfile --filter . --filter '@t3tools/web...' --filter '@t3tools/oxlint-plugin-t3code...' }
Set-Location 'apps\web'
Invoke-Step { npx -y $pnpm exec vp build }
Write-Host "Built $source\apps\web\dist"
