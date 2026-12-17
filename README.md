# Antigravity Welcome Splash — Official Antigravity Plugin × AI Startup Animation

零依赖、纯 HTML5 Canvas 打造的 Apple 风格霓虹手写体启动动画，**本仓库根目录即为标准 Google Antigravity 原生插件（`antigravity-welcome-splash`）**，内置官方 **Antigravity 彩色渐变 Logo**、可视化设置界面（自由修改欢迎文字、字体样式与字号大小）、自适应视口渲染（禁止强制全屏、零裁切不变形）以及 Windows 无侵入式启动器；同时附带 **DeepSeek 蓝鲸版** 动画与独立 DSH 插件仓库链接。

Zero-dependency HTML5 Canvas startup splash animation & native **Google Antigravity Plugin** (`plugin.json` + `skills/welcome-splash/SKILL.md` + visual `settings.html` studio + non-invasive Windows launcher) featuring Apple-style glowing cursive handwriting and the official **Antigravity** multi-color arch logo.

---

## 🌐 Live Demo / 在线一键体验

无需下载，点击即可在浏览器直接体验或打开可视化设置面板：

- ✨ **Antigravity 反重力版动画**：https://shimoxi2008.github.io/ai-app-welcome-splash/
- 🎨 **Antigravity 可视化设置界面（改文字/字体/字号 + 多窗口自适应预览）**：https://shimoxi2008.github.io/ai-app-welcome-splash/settings.html
- 🐋 **DeepSeek 蓝鲸版动画**：https://shimoxi2008.github.io/ai-app-welcome-splash/deepseek.html
- 🔗 **URL 自定义参数示例**：[Welcome YourName (在线预览)](https://shimoxi2008.github.io/ai-app-welcome-splash/?text=Welcome+YourName&fontSize=112)

---

## 🧩 Install as an Antigravity Plugin / 安装为 Antigravity 原生插件

本仓库已包含标准 Antigravity 插件清单 [`plugin.json`](./plugin.json)、插件图标 [`assets/logo.svg`](./assets/logo.svg) 以及内置技能 [`skills/welcome-splash/SKILL.md`](./skills/welcome-splash/SKILL.md)（首次安装默认显示 `Welcome Antigravity`）。

### 方式 1：使用 Antigravity CLI 一键安装（推荐）

```bash
agy plugin install https://github.com/Shimoxi2008/ai-app-welcome-splash
```

### 方式 2：克隆到 Antigravity 插件目录（全平台通用）

**Windows (PowerShell)：**

```powershell
git clone https://github.com/Shimoxi2008/ai-app-welcome-splash.git "$env:USERPROFILE\.gemini\config\plugins\antigravity-welcome-splash"
```

**macOS / Linux：**

```bash
git clone https://github.com/Shimoxi2008/ai-app-welcome-splash.git ~/.gemini/config/plugins/antigravity-welcome-splash
```

或下载仓库后直接运行一键安装脚本（自动复制到 Antigravity 插件目录并可选配置桌面启动快捷方式）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-agy-plugin.ps1 -WithShortcut
```

### 安装后的对话指令与可视化设置

安装完成后，Antigravity 会自动发现 `antigravity-welcome-splash` 插件，你可以直接在对话中对 Antigravity 说：

- **启用桌面启动动画**：「帮我安装并启用 Antigravity 反重力启动动画」
- **可视化自定义**：「打开反重力启动动画的可视化设置页面，修改欢迎文字、字体和字号」
- **一句话改字/改字号**：「把启动动画欢迎文字改成 Welcome Alex，字号设为 120px」
- **一键还原**：「帮我恢复 Antigravity 原始快捷方式」

也可以在插件目录手动启动本地可视化设置中心（点击「保存设置」直接写入 `splash-config.js`）：

```powershell
node .\settings-server.mjs
```

---

## ✨ Features / 核心特性

- **Native Antigravity Plugin Bundle**：遵循 Antigravity 插件规范（`plugin.json` + `assets/logo.svg` + `skills/welcome-splash/SKILL.md`），可在 Antigravity 的 **Customizations / Plugins** 页面统一开关与管理。
- **Official Antigravity Logo & Multi-Color Mesh**：精确矢量描绘官方 Antigravity 拱形轮廓与黄/绿/红/蓝径向渐变，配合 7 层彩色同心反重力涟漪转场。
- **Visual Settings Studio (`settings.html`)**：支持实时修改 **欢迎文字内容**、**6 种字体样式（含自定义本机字体）**、**字号大小（`40px ~ 160px`）** 与 **播放倍速**，并内置标准/紧凑/竖屏/超宽多尺寸窗口模拟预览。
- **Host-Adaptive Sizing (No Forced Fullscreen)**：严格按宿主视口安全区等比缩放，禁止强制全屏，杜绝任意窗口比例下的画面裁切与 Logo 变形。
- **Non-Invasive Windows Desktop Integration**：不修改 `Antigravity.exe` 本体文件，安装前自动备份原始快捷方式，支持一键还原。

---

## 🐋 DeepSeek Harness (DSH) 独立蓝鲸插件

如果你使用 **DeepSeek Harness (DSH)** 桌面端，请使用专门为 DSH 打包的蓝鲸版独立插件仓库：

- **独立仓库**：[Shimoxi2008/dsh-whale-welcome-splash](https://github.com/Shimoxi2008/dsh-whale-welcome-splash)
- **一键安装到 DSH Desktop**：
  ```bash
  dsh plugin --profile desktop add github:Shimoxi2008/dsh-whale-welcome-splash
  ```

---

## ⚙️ Manual CLI Customization / 命令行快捷配置（可选）

### 1. 交互式改字/改字体/改字号向导

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\customize.ps1
```

### 2. 直接编辑 `splash-config.js`

```js
window.SPLASH_CONFIG = {
  text: 'Welcome Antigravity', // 任意英文 / 中文 / 数字 / 符号
  font: 'cursive-vector',      // 'cursive-vector' | 'calligraphy' | 'modern' | 'serif' | 'mono' | 'custom'
  customFont: '',              // 当 font 为 'custom' 时填写本机字体名（如 'KaiTi'）
  fontSize: 96,                // 字号大小 (40..160)
  speed: 1,                    // 播放倍速 (0.5..2.0)
  allowSkip: true              // 允许点击或按 Esc 跳过
};
```

### 3. 手动安装 / 还原 Windows 桌面启动快捷方式

```powershell
# 启用（自动备份原快捷方式）
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-shortcut.ps1

# 仅预览启动动画（不拉起应用）
powershell -NoProfile -ExecutionPolicy Bypass -File .\launch-antigravity.ps1 -SplashOnly

# 还原原始快捷方式
powershell -NoProfile -ExecutionPolicy Bypass -File .\restore-shortcut.ps1
```

---

## 📁 Project Structure / 目录结构

```text
ai-app-welcome-splash/
├── plugin.json                      # Antigravity 原生插件清单
├── assets/
│   └── logo.svg                     # Antigravity 官方 Logo 插件图标
├── skills/
│   └── welcome-splash/SKILL.md      # Antigravity Agent 内置启动动画技能
├── index.html                       # Antigravity 启动动画（自适应 + 自定义文字/字体/字号）
├── settings.html                    # 可视化设置与多尺寸预览界面
├── settings-server.mjs              # 本地设置服务（直写 splash-config.js）
├── splash-config.js                 # 启动动画默认配置（默认 Welcome Antigravity）
├── install-agy-plugin.ps1           # 一键安装为本机 Antigravity 插件
├── customize.ps1                    # 交互式文字/字体/字号配置向导
├── launch-antigravity.ps1 / .vbs    # 无侵入式 Windows 启动器
├── install-shortcut.ps1             # 备份并安装 Antigravity 快捷方式
├── restore-shortcut.ps1             # 一键还原原始快捷方式
├── deepseek.html                    # DeepSeek 蓝鲸版网页动画
├── dsh-whale-welcome-splash/        # DeepSeek 蓝鲸版 DSH 插件归档
├── .gitignore
├── LICENSE
└── README.md
```

---

## 📄 License

[MIT](./LICENSE)
