# Installs, updates or repairs M3 for T3 Code on Windows. Run the same command each time:
#   irm https://github.com/GreatAlaskaCo-Dev/m3/releases/latest/download/install.ps1 | iex
# It asks once whether to make the window translucent, which changes a file in T3 Code, and
# remembers the answer. To change the answer, or to remove M3, add -Translucent, -Solid or -Uninstall:
#   & ([scriptblock]::Create((irm https://github.com/GreatAlaskaCo-Dev/m3/releases/latest/download/install.ps1))) -Uninstall
function Install-M3 {
  param(
    [switch]$Translucent,
    [switch]$Solid,
    [switch]$Uninstall,
    [string]$Zip,
    [string]$AppFolder = (Join-Path $env:LOCALAPPDATA 'Programs\t3code'),
    [string]$T3Home = $(if ($env:T3CODE_HOME) { $env:T3CODE_HOME } else { Join-Path $env:USERPROFILE '.t3' }),
    [string]$Folder = (Join-Path $env:USERPROFILE 'M3')
  )
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue' # the progress bar makes downloads many times slower
  $release = 'v0.1.18-m3.6'
  $t3Version = '0.1.18'
  $download = "https://github.com/GreatAlaskaCo-Dev/m3/releases/download/$release/M3-$t3Version-windows.zip"
  $themeNames = 'm3-glass.json', 'm3-glass-dark.json'

  $asar = Join-Path $AppFolder 'resources\app.asar'
  $themes = Join-Path $T3Home 'userdata\themes'
  $settingsFile = Join-Path $T3Home 'userdata\desktop-settings.json'

  function Test-SameFile($One, $Two) {
    (Test-Path -LiteralPath $One) -and (Test-Path -LiteralPath $Two) -and
    (Get-FileHash -LiteralPath $One).Hash -eq (Get-FileHash -LiteralPath $Two).Hash
  }
  function Test-M3Frontend($Path) {
    $index = Join-Path $Path 'index.html'
    (Test-Path -LiteralPath $index) -and
    [bool](Select-String -LiteralPath $index -Pattern '<title>M3' -SimpleMatch -Quiet)
  }
  function Test-Translucent {
    [bool](Select-String -LiteralPath $asar -Pattern '"main": "m3-window.cjs"' -SimpleMatch -Quiet)
  }
  function Get-T3Process {
    $inside = (Resolve-Path -LiteralPath $AppFolder).ProviderPath.TrimEnd('\') + '\'
    Get-Process | Where-Object { $_.Path -and $_.Path.StartsWith($inside, 'OrdinalIgnoreCase') }
  }
  function Wait-T3Closed {
    if (-not (Get-T3Process)) { return }
    Write-Host ''
    Write-Host 'Ready. Quit T3 Code when you reach a good stopping point, and this will finish by itself.' -ForegroundColor Yellow
    Write-Host 'Quitting stops chats that are still working. Leave this window open.'
    $waited = 0
    while (Get-T3Process) {
      Start-Sleep 2
      $waited += 2
      if ($waited % 300 -eq 0) {
        Write-Host 'Still waiting. If you already quit T3 Code, end it in Task Manager.'
      }
    }
  }
  function Set-Window([bool]$Glass, $Script) {
    if ((Test-Translucent) -eq $Glass -and -not $Glass) { return }
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-AppFolder', $AppFolder)
    if (-not $Glass) { $arguments += '-Undo' }
    & powershell.exe @arguments | Out-Null
    if ($LASTEXITCODE -ne 0 -or (Test-Translucent) -ne $Glass) {
      throw 'The T3 Code window could not be changed. The message above says why.'
    }
  }

  if (-not (Test-Path -LiteralPath $asar)) {
    throw "T3 Code was not found in $AppFolder. Install T3 Code $t3Version first."
  }

  # Update the folder T3 Code already uses when it came from the M3 zip, so nothing has to be chosen again.
  $chosen = $null
  if (Test-Path -LiteralPath $settingsFile) {
    $chosen = (Get-Content -LiteralPath $settingsFile -Raw | ConvertFrom-Json).customFrontend.directory
  }
  if ($chosen -and (Test-M3Frontend $chosen) -and (Split-Path $chosen -Leaf) -eq 'dist' -and
    (Test-Path -LiteralPath (Join-Path (Split-Path $chosen) 'm3-glass.json'))) {
    $Folder = Split-Path $chosen
  }
  $dist = Join-Path $Folder 'dist'
  $versionFile = Join-Path $Folder 'version.txt'
  $choiceFile = Join-Path $Folder 'window.txt'

  if ($Uninstall) {
    if ($chosen -eq $dist) {
      throw 'T3 Code is still using M3. In T3 Code, press Alt, choose View > Restore Bundled Frontend, pick another theme in Settings > Appearance, then run this again.'
    }
    if (Test-Translucent) {
      Wait-T3Closed
      Set-Window $false (Join-Path $Folder 'translucent.ps1')
    }
    foreach ($name in $themeNames) {
      Remove-Item -LiteralPath (Join-Path $themes $name) -Force -ErrorAction SilentlyContinue
    }
    if (Test-M3Frontend $dist) { Remove-Item -LiteralPath $dist -Recurse -Force }
    foreach ($name in $themeNames + 'install.ps1', 'translucent.ps1', 'm3-window.cjs', 'README.md', 'LICENSE', 'version.txt', 'window.txt') {
      Remove-Item -LiteralPath (Join-Path $Folder $name) -Force -ErrorAction SilentlyContinue
    }
    # Anything else in the folder is not from M3, so it stays.
    if ((Test-Path -LiteralPath $Folder) -and -not (Get-ChildItem -LiteralPath $Folder -Force)) {
      Remove-Item -LiteralPath $Folder
    }
    Write-Host 'M3 is removed, and T3 Code is back to the original.' -ForegroundColor Green
    return
  }

  $app = Get-ChildItem -LiteralPath $AppFolder -Filter '*.exe' |
    Where-Object { $_.Name -notlike 'Uninstall*' } | Sort-Object Length -Descending | Select-Object -First 1
  $found = $app.VersionInfo.ProductVersion -replace '^(\d+\.\d+\.\d+)\.0$', '$1'
  if ($found -ne $t3Version) {
    throw "This M3 is for T3 Code $t3Version, and you have $found. Look for a newer M3 at https://github.com/GreatAlaskaCo-Dev/m3/releases"
  }

  if ((Test-Path -LiteralPath $dist) -and -not (Test-M3Frontend $dist)) {
    throw "$dist already exists and is not from M3. Move it somewhere else, then run this again."
  }

  $blurSupported = [Environment]::OSVersion.Version.Build -ge 22621
  $wantGlass = $false
  if ($blurSupported -and -not $Solid) {
    if ($Translucent -or (Test-Translucent)) {
      $wantGlass = $true
    } elseif (Test-Path -LiteralPath $choiceFile) {
      $wantGlass = (Get-Content -LiteralPath $choiceFile -Raw).Trim() -eq 'translucent'
    } else {
      Write-Host 'M3 can let a blurred view of your desktop show through the window.'
      Write-Host 'That changes one file in T3 Code, app.asar. The original is kept, and uninstalling M3 puts it back.'
      $wantGlass = (Read-Host 'Make the window translucent? (y/n)') -match '^\s*y'
    }
  }

  $current = (Test-Path -LiteralPath $versionFile) -and
    (Get-Content -LiteralPath $versionFile -Raw).Trim() -eq $release -and (Test-M3Frontend $dist)
  foreach ($name in $themeNames) {
    $current = $current -and (Test-SameFile (Join-Path $Folder $name) (Join-Path $themes $name))
  }
  $current = $current -and (Test-Translucent) -eq $wantGlass

  if ($current) {
    Write-Host "M3 $release is already installed and nothing needs repair."
  } else {
    $new = Join-Path $Folder '.m3-new'
    if (Test-Path -LiteralPath $new) { Remove-Item -LiteralPath $new -Recurse -Force }
    New-Item -ItemType Directory -Force $new | Out-Null
    try {
      $package = $Zip
      if (-not $package) {
        $package = Join-Path $new 'M3.zip'
        Write-Host "Downloading M3 $release (about 80 MB)..."
        Invoke-WebRequest $download -OutFile $package -UseBasicParsing
      }
      Write-Host 'Unpacking...'
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      try { [IO.Compression.ZipFile]::ExtractToDirectory($package, $new) }
      catch { throw "The M3 download could not be unpacked. Run the command again. ($($_.Exception.Message))" }
      $files = Join-Path $new 'M3'
      if (-not (Test-M3Frontend (Join-Path $files 'dist')) -or
        (Get-Content -LiteralPath (Join-Path $files 'version.txt') -Raw).Trim() -ne $release) {
        throw 'The M3 download is incomplete. Run the command again.'
      }

      Wait-T3Closed
      Write-Host 'Installing...'
      $old = Join-Path $new 'old-dist'
      if (Test-Path -LiteralPath $dist) { Move-Item -LiteralPath $dist -Destination $old }
      try {
        Move-Item -LiteralPath (Join-Path $files 'dist') -Destination $dist
      } catch {
        if ((Test-Path -LiteralPath $old) -and -not (Test-Path -LiteralPath $dist)) {
          Move-Item -LiteralPath $old -Destination $dist
        }
        throw
      }
      Get-ChildItem -LiteralPath $files -File | Where-Object Name -ne 'version.txt' |
        Copy-Item -Destination $Folder -Force
      New-Item -ItemType Directory -Force $themes | Out-Null
      foreach ($name in $themeNames) {
        Copy-Item -LiteralPath (Join-Path $Folder $name) -Destination $themes -Force
      }

      Set-Window $wantGlass (Join-Path $Folder 'translucent.ps1')
      # Written last, so an interrupted install is repaired by the next run.
      Copy-Item -LiteralPath (Join-Path $files 'version.txt') -Destination $versionFile -Force
      Write-Host "M3 $release is installed." -ForegroundColor Green
    } finally {
      Remove-Item -LiteralPath $new -Recurse -Force -ErrorAction SilentlyContinue
    }
  }

  if ($blurSupported) {
    Set-Content -LiteralPath $choiceFile -Value $(if ($wantGlass) { 'translucent' } else { 'solid' }) -Encoding Ascii
  }

  Write-Host ''
  if ($wantGlass) {
    $personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    if ((Get-ItemProperty $personalize -ErrorAction SilentlyContinue).EnableTransparency -eq 0) {
      Write-Host 'To see the blur, turn on Transparency effects in Settings > Personalization > Colors.' -ForegroundColor Yellow
    }
  } elseif (-not $blurSupported) {
    Write-Host 'This version of Windows cannot blur the window, so it stays solid. That needs Windows 11 22H2 or later.'
  }
  if ($chosen -eq $dist) {
    Write-Host 'Open T3 Code. It already uses M3.'
  } else {
    Write-Host 'One step is left, only this once. Open T3 Code and:'
    Write-Host '  1. Press Alt, then choose View > Use Custom Frontend...'
    Write-Host "  2. Enter $dist"
    Write-Host '  3. Choose Trust and Use'
  }
  Write-Host 'The themes are M3 Glass and M3 Glass Dark, in Settings > Appearance.'
}

try { Install-M3 @args } catch { Write-Host "M3 stopped: $($_.Exception.Message)" -ForegroundColor Red }
