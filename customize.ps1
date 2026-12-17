$ErrorActionPreference = 'Stop'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigPath = Join-Path $SplashDir 'splash-config.js'

Write-Host ""
Write-Host "=== Antigravity Welcome Splash Customizer ===" -ForegroundColor Cyan
Write-Host "Customize the opening greeting text, font style, and font size."
Write-Host ""

$newText = Read-Host "Enter opening text (e.g. Welcome Antigravity / Welcome Alex / Hello World) [default: Welcome Antigravity]"
if ([string]::IsNullOrWhiteSpace($newText)) {
  $newText = 'Welcome Antigravity'
}
$newText = $newText.Trim()

Write-Host ""
Write-Host "Select font style:"
Write-Host "  1) Apple Cursive (default single-stroke handwriting)"
Write-Host "  2) Calligraphy (Script / KaiTi)"
Write-Host "  3) Modern Thin (Minimal Sans)"
Write-Host "  4) Editorial Serif (Italic Serif)"
Write-Host "  5) Cyber Mono (Developer Monospace)"
Write-Host "  6) Custom system font name"
$choice = Read-Host "Choice [1-6, default: 1]"

$fontMap = @{
  '1' = 'cursive-vector'
  '2' = 'calligraphy'
  '3' = 'modern'
  '4' = 'serif'
  '5' = 'mono'
  '6' = 'custom'
}
$selectedFont = if ($fontMap.ContainsKey($choice)) { $fontMap[$choice] } else { 'cursive-vector' }
$customFont = ''
if ($selectedFont -eq 'custom') {
  $customFont = (Read-Host "Enter installed font name (e.g. Georgia, Segoe Script, KaiTi)").Trim()
}

$rawSize = Read-Host "Enter font size in px [40-160, default: 96]"
$fontSize = 96
if (-not [string]::IsNullOrWhiteSpace($rawSize)) {
  $parsed = 0
  if ([int]::TryParse($rawSize.Trim(), [ref]$parsed)) {
    $fontSize = [Math]::Max(40, [Math]::Min(160, $parsed))
  }
}

$escapedText = $newText.Replace('\', '\\').Replace("'", "\'")
$escapedCustom = $customFont.Replace('\', '\\').Replace("'", "\'")

$js = @"
// Shared Antigravity startup splash configuration
window.SPLASH_CONFIG = {
  text: '$escapedText',
  font: '$selectedFont',
  customFont: '$escapedCustom',
  fontSize: $fontSize,
  speed: 1,
  allowSkip: true
};
"@

[System.IO.File]::WriteAllText($ConfigPath, $js, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host "Saved to: $ConfigPath" -ForegroundColor Green
Write-Host "Opening text: $newText | Font: $selectedFont | Size: ${fontSize}px" -ForegroundColor Green
Write-Host "Next time you launch Antigravity, your customized splash will play automatically!"
