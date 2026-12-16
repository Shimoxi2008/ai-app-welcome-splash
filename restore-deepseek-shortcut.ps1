$ErrorActionPreference = 'Stop'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackupPath = Join-Path $SplashDir 'backup-deepseek-shortcuts.json'

if (-not (Test-Path $BackupPath)) {
  throw "Backup file not found: $BackupPath"
}

$wsh = New-Object -ComObject WScript.Shell
$entries = Get-Content -Path $BackupPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($entries -isnot [System.Array]) { $entries = @($entries) }

foreach ($e in $entries) {
  $sc = $wsh.CreateShortcut($e.Path)
  $sc.TargetPath       = $e.TargetPath
  $sc.Arguments        = $e.Arguments
  $sc.WorkingDirectory = $e.WorkingDirectory
  $sc.IconLocation     = if ($e.IconLocation) { $e.IconLocation } else { "$($e.TargetPath),0" }
  $sc.Description      = $e.Description
  $sc.Save()
  Write-Output "Restored: $($e.Path) -> $($e.TargetPath)"
}
