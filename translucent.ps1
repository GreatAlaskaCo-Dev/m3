# Lets the desktop show through the T3 Code window on Windows 11, for the M3 Glass themes.
# It adds m3-window.cjs to T3 Code's app.asar and keeps the original next to it.
#   Turn on:  powershell -ExecutionPolicy Bypass -File translucent.ps1
#   Turn off: powershell -ExecutionPolicy Bypass -File translucent.ps1 -Undo
# A T3 Code update replaces app.asar, which also turns this off.
param(
  [switch]$Undo,
  [string]$AppFolder = (Join-Path $env:LOCALAPPDATA 'Programs\t3code')
)
$ErrorActionPreference = 'Stop'

$asar = Join-Path $AppFolder 'resources\app.asar'
$original = "$asar.m3-original"
$pending = "$asar.m3-new"
$addon = Join-Path $PSScriptRoot 'm3-window.cjs'
$bytesAsText = [Text.Encoding]::GetEncoding(28591)
$oldMain = '"main": "apps/desktop/dist-electron/boot.cjs"'
$newMain = '"main": "m3-window.cjs"'.PadRight($oldMain.Length)

if (-not (Test-Path -LiteralPath $asar)) { throw "T3 Code was not found in $AppFolder." }
$folder = (Resolve-Path -LiteralPath $AppFolder).ProviderPath.TrimEnd('\') + '\'
$running = Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith($folder, 'OrdinalIgnoreCase') }
if ($running) { throw 'T3 Code is running. Quit it completely, then run this again.' }

$changed = $bytesAsText.GetString([IO.File]::ReadAllBytes($asar)).Contains($newMain)

if ($Undo) {
  if (-not $changed) { Write-Host 'T3 Code is already the original. Nothing to undo.'; return }
  if (-not (Test-Path -LiteralPath $original)) { throw "The original is missing: $original. Reinstall T3 Code to restore it." }
  Move-Item -LiteralPath $original -Destination $asar -Force
  Write-Host 'Restored the original T3 Code window.'
  return
}

if ($changed -and -not (Test-Path -LiteralPath $original)) {
  throw "The original is missing: $original. Reinstall T3 Code, then run this again."
}
# After a T3 Code update the saved original is out of date, so save the new one.
if (-not $changed) { Copy-Item -LiteralPath $asar -Destination $original -Force }

# app.asar is four 32-bit numbers, a JSON list of files padded to 4 bytes, then the files.
$source = [IO.File]::ReadAllBytes($original)
$jsonLength = [BitConverter]::ToInt32($source, 12)
$dataStart = 8 + [BitConverter]::ToInt32($source, 4)
$json = [Text.Encoding]::UTF8.GetString($source, 16, $jsonLength)
$data = $bytesAsText.GetString($source, $dataStart, $source.Length - $dataStart)
$start = '{"files":{'
$at = $data.IndexOf($oldMain, [StringComparison]::Ordinal)
if (-not $json.StartsWith($start, [StringComparison]::Ordinal) -or $at -lt 0 -or
  $data.IndexOf($oldMain, $at + 1, [StringComparison]::Ordinal) -ge 0) {
  throw 'This T3 Code version is built differently, so M3 left it alone.'
}
$addonBytes = [IO.File]::ReadAllBytes($addon)
$json = $start + "`"m3-window.cjs`":{`"size`":$($addonBytes.Length),`"offset`":`"$($data.Length)`"}," + $json.Substring($start.Length)
$jsonBytes = [Text.Encoding]::UTF8.GetBytes($json)
$padded = [int]([Math]::Ceiling($jsonBytes.Length / 4) * 4)
$mainBytes = $bytesAsText.GetBytes($newMain)
[Array]::Copy($mainBytes, 0, $source, $dataStart + $at, $mainBytes.Length)

$file = [IO.File]::Create($pending)
try {
  foreach ($number in 4, ($padded + 8), ($padded + 4), $jsonBytes.Length) {
    $file.Write([BitConverter]::GetBytes([int]$number), 0, 4)
  }
  $file.Write($jsonBytes, 0, $jsonBytes.Length)
  $file.Write((New-Object byte[] 4), 0, $padded - $jsonBytes.Length)
  $file.Write($source, $dataStart, $source.Length - $dataStart)
  $file.Write($addonBytes, 0, $addonBytes.Length)
} finally { $file.Dispose() }
Move-Item -LiteralPath $pending -Destination $asar -Force
Write-Host 'The T3 Code window is now translucent. Start T3 Code and choose an M3 Glass theme.'
