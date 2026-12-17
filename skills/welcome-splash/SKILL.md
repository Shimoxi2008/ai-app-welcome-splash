---
name: welcome-splash
description: Install, customize, preview, and restore the Antigravity Welcome Splash startup animation (official Antigravity logo, custom welcome text, font style, font size, and host-adaptive non-invasive Windows desktop launcher).
---

# Antigravity Welcome Splash Skill

This skill belongs to the `antigravity-welcome-splash` Antigravity plugin. All scripts, HTML assets, and config live in this plugin's root directory (two levels above this `SKILL.md` file: `../../`).

## Safety & Architecture Guarantees

- **Non-invasive only**: NEVER modify `Antigravity.exe` or any files inside the Antigravity installation directory. Desktop integration works strictly by backing up and updating Windows Desktop / Start Menu shortcuts to invoke `launch-antigravity.vbs`.
- **Host-adaptive sizing (no forced fullscreen)**: `index.html` and `settings.html` strictly adapt to the current viewport size with 1:1 aspect ratio and zero clipping; do NOT force OS fullscreen unless the user explicitly asks for `-TrueFullscreen`.
- **Default text for fresh installs**: `Welcome Antigravity`, customizable freely by the user.

## Supported User Workflows

Resolve `<PLUGIN_ROOT>` as the parent directory of `skills/welcome-splash/` (i.e. where `plugin.json`, `index.html`, `settings.html`, and `splash-config.js` live).

### 1. Install / Enable Antigravity Startup Animation (Windows)

Run the non-invasive shortcut installer:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<PLUGIN_ROOT>\install-shortcut.ps1"
```

- Automatically backs up existing Desktop and Start Menu `Antigravity.lnk` shortcuts to `backup-shortcuts.json` before updating them.
- Inform the user that if Antigravity was previously pinned to the Windows taskbar, they should unpin the old taskbar icon and re-pin the updated Desktop shortcut.

### 2. Open Visual Settings Studio (Text, Font Style, Font Size, Live Preview)

Start the zero-dependency local settings server (persists directly to `splash-config.js` on Save):

```powershell
node "<PLUGIN_ROOT>\settings-server.mjs"
```

Then open the printed `http://127.0.0.1:<port>/settings.html` URL in the browser (using the `browser` subagent if interactive preview is requested, or letting the user open it). In `settings.html`, users can visually customize:
- **欢迎文字内容 (`text`)**
- **字体样式 (`font` + `customFont`)**: `cursive-vector`, `calligraphy`, `modern`, `serif`, `mono`, `custom`
- **字号大小 (`fontSize`)**: `40px ~ 160px` (default `96px`, auto-clamped to viewport safe area)
- **播放倍速 (`speed`)**: `0.5x ~ 2.0x`

### 3. Direct Customization via Chat or CLI

When the user asks to change text, font style, or font size directly in chat (e.g., "把启动文字改成 Welcome Alex，字号 120px"), update `<PLUGIN_ROOT>\splash-config.js` directly with valid UTF-8 JS:

```js
window.SPLASH_CONFIG = {
  text: 'Welcome Alex',
  font: 'cursive-vector', // 'cursive-vector' | 'calligraphy' | 'modern' | 'serif' | 'mono' | 'custom'
  customFont: '',
  fontSize: 120,          // 40..160
  speed: 1,               // 0.5..2.0
  allowSkip: true
};
```

Or run the interactive PowerShell wizard:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<PLUGIN_ROOT>\customize.ps1"
```

### 4. Preview Only (Without Launching Antigravity)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<PLUGIN_ROOT>\launch-antigravity.ps1" -SplashOnly
```

### 5. Restore Original Shortcuts / Uninstall Startup Hook

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<PLUGIN_ROOT>\restore-shortcut.ps1"
```
