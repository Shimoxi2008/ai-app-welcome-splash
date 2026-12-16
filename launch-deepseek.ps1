param(
  [string]$Text = "",
  [switch]$SplashOnly,
  [switch]$TrueFullscreen
)

$ErrorActionPreference = 'SilentlyContinue'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$HtmlPath   = Join-Path $SplashDir 'deepseek.html'
$ProfileDir = Join-Path $env:LOCALAPPDATA 'AntigravityWelcomeSplashProfile'
$BackupPath = Join-Path $SplashDir 'backup-deepseek-shortcuts.json'

# Read exact UTF-8 target path from backup JSON (avoids any PS 5.1 non-ASCII literal issues)
$TargetExe = ""
$TargetWorkDir = ""
if (Test-Path $BackupPath) {
  $entries = Get-Content -Path $BackupPath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($entries -isnot [System.Array]) { $entries = @($entries) }
  $first = $entries | Where-Object { $_.TargetPath -and (Test-Path $_.TargetPath) } | Select-Object -First 1
  if ($first) {
    $TargetExe = $first.TargetPath
    $TargetWorkDir = $first.WorkingDirectory
  }
}

# Fallback discovery across common Windows install paths if backup JSON is absent
if (-not $TargetExe) {
  $searchRoots = @(
    "$env:LOCALAPPDATA\Programs",
    "$env:LOCALAPPDATA",
    "$env:ProgramFiles",
    "${env:ProgramFiles(x86)}"
  ) | Where-Object { Test-Path $_ }
  foreach ($root in $searchRoots) {
    $found = Get-ChildItem -Path $root -Filter 'DeepSeek Harness.exe' -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) {
      $TargetExe = $found.FullName
      $TargetWorkDir = $found.DirectoryName
      break
    }
  }
}

# Win32 helpers to keep splash topmost until completion, then maximize & focus DeepSeek Harness
Add-Type @"
using System;
using System.Runtime.InteropServices;

[StructLayout(LayoutKind.Sequential)]
public struct DsSplashRect {
  public int Left;
  public int Top;
  public int Right;
  public int Bottom;
}

public static class DsSplashWin32 {
  public static readonly IntPtr HWND_TOPMOST = new IntPtr(-1);
  public const uint SWP_NOMOVE = 0x0002;
  public const uint SWP_NOSIZE = 0x0001;
  public const uint SWP_SHOWWINDOW = 0x0040;
  public const int SW_SHOWMAXIMIZED = 3;
  public const int SM_CXSCREEN = 0;
  public const int SM_CYSCREEN = 1;

  [DllImport("user32.dll")]
  public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

  [DllImport("user32.dll")]
  public static extern bool SetForegroundWindow(IntPtr hWnd);

  [DllImport("user32.dll")]
  public static extern bool BringWindowToTop(IntPtr hWnd);

  [DllImport("user32.dll")]
  public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

  [DllImport("user32.dll")]
  public static extern bool GetWindowRect(IntPtr hWnd, out DsSplashRect lpRect);

  [DllImport("user32.dll")]
  public static extern int GetSystemMetrics(int nIndex);
}
"@

function Get-DeepSeekMainHandle {
  $p = Get-Process -ErrorAction SilentlyContinue |
    Where-Object {
      ($_.ProcessName -eq 'DeepSeek Harness' -or $_.ProcessName -like '*DeepSeek*') -and
      $_.MainWindowHandle -ne [IntPtr]::Zero
    } |
    Select-Object -First 1
  if ($p) { return $p.MainWindowHandle }
  return [IntPtr]::Zero
}

# Prefer Chrome for clean frameless --app fullscreen, fall back to Edge
$browserCandidates = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$browserExe = $browserCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

$uri = ([System.Uri]$HtmlPath).AbsoluteUri + '?mode=splash'
if ($Text) {
  $uri += '&text=' + [System.Uri]::EscapeDataString($Text)
}

if (-not (Test-Path $ProfileDir)) {
  New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
}

$splashProc = $null
$splashHwnd = [IntPtr]::Zero
if ($browserExe -and (Test-Path $HtmlPath)) {
  $browserArgs = @(
    "--app=$uri",
    "--start-fullscreen",
    "--no-first-run",
    "--no-default-browser-check",
    "--disable-extensions",
    "--disable-sync",
    "--disable-background-networking",
    "--disable-features=msEdgeFRE,msEdgeSidebarV2",
    "--force-dark-mode",
    "--user-data-dir=`"$ProfileDir`""
  )
  $splashProc = Start-Process -FilePath $browserExe -ArgumentList $browserArgs -PassThru

  $pinDeadline = [DateTime]::UtcNow.AddSeconds(3.0)
  while ($splashProc -and -not $splashProc.HasExited -and [DateTime]::UtcNow -lt $pinDeadline) {
    $splashProc.Refresh()
    if ($splashProc.MainWindowHandle -ne [IntPtr]::Zero) {
      $splashHwnd = $splashProc.MainWindowHandle
      [DsSplashWin32]::SetWindowPos($splashHwnd, [DsSplashWin32]::HWND_TOPMOST, 0, 0, 0, 0,
        [DsSplashWin32]::SWP_NOMOVE -bor [DsSplashWin32]::SWP_NOSIZE -bor [DsSplashWin32]::SWP_SHOWWINDOW) | Out-Null
      [DsSplashWin32]::SetForegroundWindow($splashHwnd) | Out-Null
      break
    }
    Start-Sleep -Milliseconds 40
  }
}

# Launch DeepSeek Harness in the background while the splash plays on top
if (-not $SplashOnly -and $TargetExe -and (Test-Path $TargetExe)) {
  Start-Sleep -Milliseconds 900
  if ($TargetWorkDir -and (Test-Path $TargetWorkDir)) {
    Start-Process -FilePath $TargetExe -WorkingDirectory $TargetWorkDir -ArgumentList '--start-maximized'
  } else {
    Start-Process -FilePath $TargetExe -ArgumentList '--start-maximized'
  }
}

# Wait until animation signals __SPLASH_DONE__ or exits; pre-maximize DeepSeek behind splash
$preMaximized = $false
if ($splashProc) {
  $hardDeadline = [DateTime]::UtcNow.AddSeconds(12.5)
  $nextCheck = [DateTime]::UtcNow.AddMilliseconds(400)
  while (-not $splashProc.HasExited -and [DateTime]::UtcNow -lt $hardDeadline) {
    $splashProc.Refresh()
    if ($splashProc.MainWindowTitle -like '*__SPLASH_DONE__*') {
      $splashProc.CloseMainWindow() | Out-Null
      Start-Sleep -Milliseconds 150
      if (-not $splashProc.HasExited) {
        Stop-Process -Id $splashProc.Id -Force -ErrorAction SilentlyContinue
      }
      break
    }

    if (-not $SplashOnly -and -not $preMaximized -and [DateTime]::UtcNow -ge $nextCheck) {
      $dsPre = Get-DeepSeekMainHandle
      if ($dsPre -ne [IntPtr]::Zero) {
        [DsSplashWin32]::ShowWindow($dsPre, [DsSplashWin32]::SW_SHOWMAXIMIZED) | Out-Null
        if ($splashHwnd -ne [IntPtr]::Zero) {
          [DsSplashWin32]::SetWindowPos($splashHwnd, [DsSplashWin32]::HWND_TOPMOST, 0, 0, 0, 0,
            [DsSplashWin32]::SWP_NOMOVE -bor [DsSplashWin32]::SWP_NOSIZE -bor [DsSplashWin32]::SWP_SHOWWINDOW) | Out-Null
          [DsSplashWin32]::SetForegroundWindow($splashHwnd) | Out-Null
        }
        $preMaximized = $true
      }
      $nextCheck = [DateTime]::UtcNow.AddMilliseconds(350)
    }

    Start-Sleep -Milliseconds 70
  }
  if (-not $splashProc.HasExited) {
    $splashProc.CloseMainWindow() | Out-Null
    Start-Sleep -Milliseconds 200
    if (-not $splashProc.HasExited) {
      Stop-Process -Id $splashProc.Id -Force -ErrorAction SilentlyContinue
    }
  }
}

# Maximize & bring DeepSeek Harness cleanly to the foreground
if (-not $SplashOnly) {
  $waitDeadline = [DateTime]::UtcNow.AddSeconds(4.5)
  $dsHwnd = [IntPtr]::Zero
  while ([DateTime]::UtcNow -lt $waitDeadline) {
    $dsHwnd = Get-DeepSeekMainHandle
    if ($dsHwnd -ne [IntPtr]::Zero) { break }
    Start-Sleep -Milliseconds 120
  }

  if ($dsHwnd -ne [IntPtr]::Zero) {
    [DsSplashWin32]::ShowWindow($dsHwnd, [DsSplashWin32]::SW_SHOWMAXIMIZED) | Out-Null
    [DsSplashWin32]::BringWindowToTop($dsHwnd) | Out-Null
    [DsSplashWin32]::SetForegroundWindow($dsHwnd) | Out-Null

    if ($TrueFullscreen) {
      Start-Sleep -Milliseconds 220
      $rect = New-Object DsSplashRect
      [DsSplashWin32]::GetWindowRect($dsHwnd, [ref]$rect) | Out-Null
      $scrW = [DsSplashWin32]::GetSystemMetrics([DsSplashWin32]::SM_CXSCREEN)
      $scrH = [DsSplashWin32]::GetSystemMetrics([DsSplashWin32]::SM_CYSCREEN)
      $winW = $rect.Right - $rect.Left
      $winH = $rect.Bottom - $rect.Top
      if ($winW -lt $scrW -or $winH -lt $scrH) {
        $wshell = New-Object -ComObject WScript.Shell
        $wshell.SendKeys('{F11}')
      }
    }
  }
}
