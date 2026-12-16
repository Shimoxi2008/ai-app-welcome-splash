param(
  [string]$Text = "",
  [switch]$SplashOnly,
  [switch]$TrueFullscreen
)

$ErrorActionPreference = 'SilentlyContinue'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$HtmlPath   = Join-Path $SplashDir 'index.html'
$ProfileDir = Join-Path $env:LOCALAPPDATA 'AntigravityWelcomeSplashProfile'
$AntigravityExe = "$env:LOCALAPPDATA\Programs\antigravity\Antigravity.exe"

# Win32 helpers to keep splash topmost until completion, then maximize & focus Antigravity
Add-Type @"
using System;
using System.Runtime.InteropServices;

[StructLayout(LayoutKind.Sequential)]
public struct SplashRect {
  public int Left;
  public int Top;
  public int Right;
  public int Bottom;
}

public static class SplashWin32 {
  public static readonly IntPtr HWND_TOPMOST = new IntPtr(-1);
  public const uint SWP_NOMOVE = 0x0002;
  public const uint SWP_NOSIZE = 0x0001;
  public const uint SWP_SHOWWINDOW = 0x0040;
  public const uint SWP_NOACTIVATE = 0x0010;
  public const int SW_SHOWMAXIMIZED = 3;
  public const int SW_RESTORE = 9;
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
  public static extern bool IsIconic(IntPtr hWnd);

  [DllImport("user32.dll")]
  public static extern bool GetWindowRect(IntPtr hWnd, out SplashRect lpRect);

  [DllImport("user32.dll")]
  public static extern int GetSystemMetrics(int nIndex);
}
"@

function Get-AntigravityMainHandle {
  $p = Get-Process -Name 'Antigravity' -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } |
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

  # Wait briefly for the splash window handle and pin it topmost
  $pinDeadline = [DateTime]::UtcNow.AddSeconds(3.0)
  while ($splashProc -and -not $splashProc.HasExited -and [DateTime]::UtcNow -lt $pinDeadline) {
    $splashProc.Refresh()
    if ($splashProc.MainWindowHandle -ne [IntPtr]::Zero) {
      $splashHwnd = $splashProc.MainWindowHandle
      [SplashWin32]::SetWindowPos($splashHwnd, [SplashWin32]::HWND_TOPMOST, 0, 0, 0, 0,
        [SplashWin32]::SWP_NOMOVE -bor [SplashWin32]::SWP_NOSIZE -bor [SplashWin32]::SWP_SHOWWINDOW) | Out-Null
      [SplashWin32]::SetForegroundWindow($splashHwnd) | Out-Null
      break
    }
    Start-Sleep -Milliseconds 40
  }
}

# Launch real Antigravity in the background while the splash plays on top
if (-not $SplashOnly -and (Test-Path $AntigravityExe)) {
  Start-Sleep -Milliseconds 900
  Start-Process -FilePath $AntigravityExe -ArgumentList '--remote-debugging-port=0', '--start-maximized'
}

# Wait until animation signals __SPLASH_DONE__ or exits (hard safety cap: 12.5s)
# While waiting, pre-maximize Antigravity behind the topmost splash so reveal has zero resize flash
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
      $agyPre = Get-AntigravityMainHandle
      if ($agyPre -ne [IntPtr]::Zero) {
        [SplashWin32]::ShowWindow($agyPre, [SplashWin32]::SW_SHOWMAXIMIZED) | Out-Null
        if ($splashHwnd -ne [IntPtr]::Zero) {
          [SplashWin32]::SetWindowPos($splashHwnd, [SplashWin32]::HWND_TOPMOST, 0, 0, 0, 0,
            [SplashWin32]::SWP_NOMOVE -bor [SplashWin32]::SWP_NOSIZE -bor [SplashWin32]::SWP_SHOWWINDOW) | Out-Null
          [SplashWin32]::SetForegroundWindow($splashHwnd) | Out-Null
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

# Maximize & bring the loaded Antigravity window cleanly to the foreground
if (-not $SplashOnly) {
  $waitDeadline = [DateTime]::UtcNow.AddSeconds(4.5)
  $agyHwnd = [IntPtr]::Zero
  while ([DateTime]::UtcNow -lt $waitDeadline) {
    $agyHwnd = Get-AntigravityMainHandle
    if ($agyHwnd -ne [IntPtr]::Zero) { break }
    Start-Sleep -Milliseconds 120
  }

  if ($agyHwnd -ne [IntPtr]::Zero) {
    [SplashWin32]::ShowWindow($agyHwnd, [SplashWin32]::SW_SHOWMAXIMIZED) | Out-Null
    [SplashWin32]::BringWindowToTop($agyHwnd) | Out-Null
    [SplashWin32]::SetForegroundWindow($agyHwnd) | Out-Null

    if ($TrueFullscreen) {
      Start-Sleep -Milliseconds 220
      $rect = New-Object SplashRect
      [SplashWin32]::GetWindowRect($agyHwnd, [ref]$rect) | Out-Null
      $scrW = [SplashWin32]::GetSystemMetrics([SplashWin32]::SM_CXSCREEN)
      $scrH = [SplashWin32]::GetSystemMetrics([SplashWin32]::SM_CYSCREEN)
      $winW = $rect.Right - $rect.Left
      $winH = $rect.Bottom - $rect.Top
      if ($winW -lt $scrW -or $winH -lt $scrH) {
        $wshell = New-Object -ComObject WScript.Shell
        $wshell.SendKeys('{F11}')
      }
    }
  }
}
