$ErrorActionPreference = 'Stop'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackupPath = Join-Path $SplashDir 'backup-shortcuts.json'
$AgyExe     = "$env:LOCALAPPDATA\Programs\antigravity\Antigravity.exe"

$wsh = New-Object -ComObject WScript.Shell

if (Test-Path $BackupPath) {
  $entries = Get-Content -Path $BackupPath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($entries -isnot [System.Array]) { $entries = @($entries) }
  foreach ($e in $entries) {
    $sc = $wsh.CreateShortcut($e.Path)
    $sc.TargetPath       = $e.TargetPath
    $sc.Arguments        = $e.Arguments
    $sc.WorkingDirectory = $e.WorkingDirectory
    $sc.IconLocation     = if ($e.IconLocation) { $e.IconLocation } else { "$AgyExe,0" }
    $sc.Description      = $e.Description
    $sc.Save()
    Write-Output "Restored: $($e.Path) -> $($e.TargetPath)"
  }
} else {
  foreach ($lnk in @(
    "$env:USERPROFILE\Desktop\Antigravity.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Antigravity.lnk"
  )) {
    if (Test-Path $lnk) {
      $sc = $wsh.CreateShortcut($lnk)
      $sc.TargetPath   = $AgyExe
      $sc.Arguments    = '--remote-debugging-port=0'
      $sc.IconLocation = "$AgyExe,0"
      $sc.Save()
      Write-Output "Restored default: $lnk"
    }
  }
}
