param(
  [switch]$WithShortcut,
  [string]$PluginDir = ''
)

$ErrorActionPreference = 'Stop'

$targetDir = if ($PluginDir) {
  $PluginDir
} else {
  Join-Path $env:USERPROFILE '.gemini\config\plugins\antigravity-welcome-splash'
}

Write-Host "[antigravity-plugin] Installing to: $targetDir"
if (-not (Test-Path -LiteralPath $targetDir)) {
  New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
}

$items = @(
  'plugin.json',
  'assets',
  'skills',
  'index.html',
  'settings.html',
  'settings-server.mjs',
  'splash-config.js',
  'customize.ps1',
  'launch-antigravity.ps1',
  'launch-antigravity.vbs',
  'install-shortcut.ps1',
  'restore-shortcut.ps1',
  'README.md',
  'LICENSE'
)

foreach ($item in $items) {
  $srcPath = Join-Path $PSScriptRoot $item
  if (Test-Path -LiteralPath $srcPath) {
    $dstPath = Join-Path $targetDir $item
    # Preserve existing user splash-config.js on upgrade
    if ($item -eq 'splash-config.js' -and (Test-Path -LiteralPath $dstPath)) {
      Write-Host '[antigravity-plugin] Keeping existing user splash-config.js'
      continue
    }
    Copy-Item -LiteralPath $srcPath -Destination $dstPath -Recurse -Force
  }
}

Write-Host '[antigravity-plugin] Plugin installed cleanly into Antigravity!'

if ($WithShortcut) {
  Write-Host '[antigravity-plugin] Installing non-invasive Antigravity startup shortcut...'
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $targetDir 'install-shortcut.ps1')
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
  Write-Host 'Next steps:'
  Write-Host '  1) Enable startup shortcut: powershell -NoProfile -ExecutionPolicy Bypass -File "' + (Join-Path $targetDir 'install-shortcut.ps1') + '"'
  Write-Host '  2) Or simply ask Antigravity: "帮我启用并定制反重力启动动画"'
}
