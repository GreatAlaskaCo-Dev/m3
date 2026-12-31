# Builds M3 from the T3 Code 0.1.18 source.
$ErrorActionPreference = 'Stop'
function Invoke-Step([scriptblock]$Step) {
  & $Step
  if ($LASTEXITCODE -ne 0) { throw "Failed: $Step" }
}
$root = $PSScriptRoot
$source = Join-Path $root 'source'
if (Test-Path $source) { throw "Delete or move $source first." }
Invoke-Step { git clone --depth 1 --branch v0.1.18 -c core.autocrlf=false -c core.longpaths=true https://github.com/pingdotgg/t3code.git $source }
Set-Location $source
Invoke-Step { git apply (Join-Path $root 'm3.patch') }
Copy-Item (Join-Path $root 'icons\*') 'apps\web\public' -Force
Invoke-Step { npx -y pnpm@12.26.0 install --frozen-lockfile --filter . --filter '@t3tools/web...' --filter '@t3tools/oxlint-plugin-t3code...' }
Set-Location 'apps\web'
Invoke-Step { npx -y pnpm@12.26.0 exec vp build }
Write-Host "Built $source\apps\web\dist"
