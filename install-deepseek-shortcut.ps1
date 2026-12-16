$ErrorActionPreference = 'Stop'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$VbsPath    = Join-Path $SplashDir 'launch-deepseek.vbs'
$BackupPath = Join-Path $SplashDir 'backup-deepseek-shortcuts.json'

if (-not (Test-Path $VbsPath)) {
  throw "Missing launcher script: $VbsPath"
}

$wsh = New-Object -ComObject WScript.Shell
$targets = @(
  "$env:USERPROFILE\Desktop\DeepSeek Harness.lnk",
  "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\DeepSeek Harness.lnk"
)

# Back up original shortcuts once (UTF-8 preserves non-ASCII paths cleanly)
if (-not (Test-Path $BackupPath)) {
  $backups = @()
  foreach ($lnk in $targets) {
    if (Test-Path $lnk) {
      $sc = $wsh.CreateShortcut($lnk)
      $backups += [PSCustomObject]@{
        Path             = $lnk
        TargetPath       = $sc.TargetPath
        Arguments        = $sc.Arguments
        WorkingDirectory = $sc.WorkingDirectory
        IconLocation     = $sc.IconLocation
        Description      = $sc.Description
      }
    }
  }
  $backups | ConvertTo-Json -Depth 4 | Set-Content -Path $BackupPath -Encoding UTF8
  Write-Output "Backed up original DeepSeek Harness shortcuts to $BackupPath"
}

# Read original executable path for official icon preservation
$origEntries = Get-Content -Path $BackupPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($origEntries -isnot [System.Array]) { $origEntries = @($origEntries) }
$origExe = ($origEntries | Where-Object { $_.TargetPath } | Select-Object -First 1).TargetPath

if (-not $origExe -or -not (Test-Path $origExe)) {
  throw "Original DeepSeek Harness executable not found: $origExe"
}

$updated = @()
foreach ($lnk in $targets) {
  if (Test-Path $lnk) {
    $sc = $wsh.CreateShortcut($lnk)
    $sc.TargetPath       = "$env:SystemRoot\System32\wscript.exe"
    $sc.Arguments        = "`"$VbsPath`""
    $sc.WorkingDirectory = $SplashDir
    $sc.IconLocation     = "$origExe,0"
    $sc.Description      = "DeepSeek Harness (with custom Welcome startup animation)"
    $sc.Save()
    $updated += $lnk
  }
}

Write-Output ("Updated DeepSeek Harness shortcuts:`n" + ($updated -join "`n"))
