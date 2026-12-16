$ErrorActionPreference = 'Stop'

$SplashDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigPath = Join-Path $SplashDir 'splash-config.js'

Write-Host ""
Write-Host "=== Welcome Splash Customizer ===" -ForegroundColor Cyan
Write-Host "Customize the opening greeting text for Antigravity & DeepSeek splash screens."
Write-Host ""

$newText = Read-Host "Enter opening text (e.g. Welcome Alex / Welcome Graphene / Hello World) [default: Welcome Graphene]"
if ([string]::IsNullOrWhiteSpace($newText)) {
  $newText = 'Welcome Graphene'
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

$escapedText = $newText.Replace('\', '\\').Replace("'", "\'")
$escapedCustom = $customFont.Replace('\', '\\').Replace("'", "\'")

$js = @"
// Shared startup splash configuration (read automatically by index.html & deepseek.html)
// Edit ``text`` below -- or run ``customize.ps1`` -- to personalize your opening greeting!
window.SPLASH_CONFIG = {
  text: '$escapedText',
  font: '$selectedFont',
  customFont: '$escapedCustom'
};
"@

[System.IO.File]::WriteAllText($ConfigPath, $js, (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host "Saved to: $ConfigPath" -ForegroundColor Green
Write-Host "Opening text: $newText | Font: $selectedFont" -ForegroundColor Green
Write-Host "Next time you launch Antigravity or DeepSeek Harness, your new greeting will play automatically!"
