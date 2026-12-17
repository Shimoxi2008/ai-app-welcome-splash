# Welcome Splash — Apple-Style Cursive × AI Logo Startup Animation

零依赖、纯 HTML5 Canvas 打造的 Apple 风格霓虹手写体启动动画，内置 **Antigravity 反重力 Logo** 与 **DeepSeek 蓝鲸** 双版本，并同时提供 **DSH 原生桌面插件** 与 Windows 无侵入式桌面启动器。

Zero-dependency HTML5 Canvas startup splash animation featuring Apple-style glowing cursive handwriting, GPU-accelerated optical bloom, and expanding logo ripple portals for **Google Antigravity** and **DeepSeek Harness (DeepSeek whale)** — complete with native DSH desktop plugins and non-invasive Windows desktop launchers.

---

## 🌐 Live Demo / 在线一键体验

无需下载，点击即可在浏览器直接体验完整启动动画（鼠标移到底部边缘可自由修改开头文字与字体）：

- ✨ **Antigravity 反重力版**：https://shimoxi2008.github.io/ai-app-welcome-splash/
- 🐋 **DeepSeek 蓝鲸版**：https://shimoxi2008.github.io/ai-app-welcome-splash/deepseek.html
- 🧩 **DSH 反重力插件多尺寸自适应预览**：https://shimoxi2008.github.io/ai-app-welcome-splash/dsh-antigravity-welcome-splash/preview/
- 🧩 **DSH 蓝鲸插件多尺寸自适应预览**：https://shimoxi2008.github.io/ai-app-welcome-splash/dsh-whale-welcome-splash/preview/
- 🎨 **URL 自定义文字示例**：[Welcome YourName (在线预览)](https://shimoxi2008.github.io/ai-app-welcome-splash/?text=Welcome+YourName)

---

## ✨ Features / 核心特性

- **Pure HTML5 Canvas & Zero Dependencies**：单文件即可直接在任意现代浏览器打开，无需 Node/构建工具或外部字体。
- **Calligraphic Single-Stroke Engine**：采用向心 Catmull-Rom 样条曲线、下笔压感粗细变化与双层离屏高斯柔光，还原流畅霓虹手写效果；支持任意英文连笔词（自动处理 `i`/`j` 补点、`t` 补横）以及内置手写笔顺中文路径（`石` `墨` `烯`）。
- **Dual Brand Editions / 双主题版本**：
  - `index.html`：**Antigravity 反重力版** — 手写问候 → 逆时针彗尾光弧 → 官方 Antigravity 拱形轮廓描边与黄/绿/红/蓝多维径向渐变填充 → 7 层彩色同心反重力涟漪扩散。
  - `deepseek.html`：**DeepSeek 版** — 手写问候 → 逆时针光弧 → 精确矢量 DeepSeek 蓝鲸轮廓描边与皇家蓝（`#4D6BFE`）实体填充 → 7 层深海蓝/冰青色同心鲸鱼涟漪扩散。
- **Non-Invasive Windows Launcher / 无侵入式本机启动器**：
  - 不篡改客户端安装包或签名文件，客户端自动更新后依然生效；
  - 静默全屏置顶播放启动动画的同时，后台预拉起目标应用并自动最大化铺满屏幕，动画结束瞬间无缝切换；
  - 安装前自动备份原始快捷方式，支持一键还原。

---

## 🚀 Quick Preview / 浏览器直接预览

双击打开以下任意文件即可在浏览器中预览完整动画：

- **Antigravity (反重力 Logo 版)**：`index.html`
- **DeepSeek (蓝鲸 Logo 版)**：`deepseek.html`

### 交互与 URL 参数

- **自定义文字**：鼠标移到页面底部边缘呼出半透明悬浮栏，输入任意文案回车即可重播。
- **快捷键**：`Space` 重播动画 / `F` 切换全屏（在 `?mode=splash` 模式下按 `Esc`、`Space` 或点击屏幕可立即跳过）。
- **URL 参数**：
  - `?text=Welcome+YourName` — 指定启动欢迎文案
  - `?loop=1` — 连续循环播放（适合展示或录屏）
  - `?mode=splash` — 纯净无边框启动模式（隐藏控制栏与光标，播完自动触发关闭）

---

## 🧩 DeepSeek Harness (DSH) 原生桌面插件（双版本可选）

提供 **Antigravity 反重力版** 与 **DeepSeek 蓝鲸版** 两套标准 DSH Cordis 桌面插件，均支持：

- **内置可视化设置页**：安装后在 DeepSeek Harness 设置页直接自定义欢迎文字内容、6 种字体样式（含自定义本机字体）与 `40px ~ 160px` 字号大小，支持实时预览与当前窗口一键重播。
- **严格宿主尺寸自适应**：禁止强制全屏，基于 `ResizeObserver` 自动适配宿主窗口尺寸（标准/紧凑/竖屏/超宽窗口均零裁切、Logo 1:1 等比不变形）。

### 1. 反重力 Logo 版插件（默认文案 `Welcome Antigravity`）

目录：[`dsh-antigravity-welcome-splash/`](./dsh-antigravity-welcome-splash/)（含预打包 `.tgz`），完全退出 DeepSeek Harness Desktop 后运行：

```bash
dsh plugin --profile desktop add https://raw.githubusercontent.com/Shimoxi2008/ai-app-welcome-splash/main/dsh-antigravity-welcome-splash/dsh-antigravity-welcome-splash-1.0.0.tgz
```

### 2. DeepSeek 蓝鲸版插件（默认文案 `Welcome DeepSeek`）

独立仓库：[Shimoxi2008/dsh-whale-welcome-splash](https://github.com/Shimoxi2008/dsh-whale-welcome-splash)，完全退出 DeepSeek Harness Desktop 后运行：

```bash
dsh plugin --profile desktop add github:Shimoxi2008/dsh-whale-welcome-splash
```

或在 DeepSeek Harness **插件管理 → 添加插件** 中直接填入 `github:Shimoxi2008/dsh-whale-welcome-splash`。

---

## 🖥️ Windows Desktop Integration / 安装到本机桌面应用（通用快捷方式版）

> 要求：Windows 10/11，本机已安装 Google Chrome 或 Microsoft Edge。

### 1. 安装到 Antigravity

在项目目录下使用 PowerShell 运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-shortcut.ps1
```

如需还原原始快捷方式：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\restore-shortcut.ps1
```

### 2. 安装到 DeepSeek Harness

在项目目录下使用 PowerShell 运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-deepseek-shortcut.ps1
```

如需还原原始快捷方式：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\restore-deepseek-shortcut.ps1
```

> **提示**：如果你之前将应用固定在 Windows 任务栏，安装后建议取消固定旧的任务栏图标，再把更新后的桌面快捷方式重新拖回任务栏固定。

---

## ⚙️ Customization / 5 秒自由定制开头文字与字体

任何人都可以用以下任意一种方式，将开头的欢迎文字改成自己的名字、昵称或任意标语（支持英文、中文、数字与符号）：

### 方式 1：运行一键改字向导（Windows 最推荐）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\customize.ps1
```

按提示输入你想显示的开头文字（例如 `Welcome Alex`、`你好 世界`）并选择字体风格，会自动写入 `splash-config.js`，**桌面 Antigravity 与 DeepSeek 快捷方式下次启动立即生效**。

### 方式 2：直接修改 `splash-config.js`

打开根目录的 `splash-config.js`，修改 `text`（以及可选的 `font`）：

```js
window.SPLASH_CONFIG = {
  text: 'Welcome YourName',    // 任意英文 / 中文 / 数字 / 符号
  font: 'cursive-vector',      // 'cursive-vector' | 'calligraphy' | 'modern' | 'serif' | 'mono' | 'custom'
  customFont: ''               // 当 font 为 'custom' 时填写任意本机字体名（如 'KaiTi'）
};
```

### 方式 3：浏览器内可视化定制并导出配置

打开 `index.html` 或 `deepseek.html`，将鼠标移到页面底部边缘呼出悬浮栏：
- 直接输入新文字回车即可实时预览（浏览器预览会自动记住）；
- 可切换 5 种字体风格或自定义系统字体；
- 点击 **Save Config** 一键导出 `splash-config.js` 覆盖到项目目录即可同步至桌面启动器。

### 更多进阶参数

- **URL 临时覆盖**：支持 `?text=Welcome+YourName&font=serif&loop=1`
- **启用 F11 真全屏（隐藏任务栏）**：在对应的 `.vbs` 或快捷方式参数中为启动脚本传入 `-TrueFullscreen`。
- **仅预览全屏启动效果（不拉起应用）**：
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\launch-antigravity.ps1 -SplashOnly
  powershell -NoProfile -ExecutionPolicy Bypass -File .\launch-deepseek.ps1 -SplashOnly
  ```

---

## 📁 Project Structure / 目录结构

```text
welcome-splash/
├── dsh-antigravity-welcome-splash/  # Native DSH desktop plugin (Antigravity logo) & .tgz
├── dsh-whale-welcome-splash/        # Native DSH desktop plugin (DeepSeek whale) & .tgz
├── splash-config.js                 # Shared opening text & font config
├── customize.ps1                    # Interactive 5-second text/font customizer
├── index.html                       # Antigravity logo splash
├── deepseek.html                    # DeepSeek whale logo splash
├── launch-antigravity.ps1 / .vbs    # Silent Windows launcher for Antigravity
├── install-shortcut.ps1             # Backup & install Antigravity shortcuts
├── restore-shortcut.ps1             # Restore original Antigravity shortcuts
├── launch-deepseek.ps1 / .vbs       # Silent Windows launcher for DeepSeek Harness
├── install-deepseek-shortcut.ps1    # Backup & install DeepSeek Harness shortcuts
├── restore-deepseek-shortcut.ps1    # Restore original DeepSeek Harness shortcuts
├── .gitignore                       # Excludes local backup-*.json & profiles
├── LICENSE                          # MIT License
└── README.md
```

---

## 📄 License

[MIT](./LICENSE)
