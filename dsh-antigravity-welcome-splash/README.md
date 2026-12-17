# dsh-antigravity-welcome-splash

**Antigravity 反重力版 Apple 风格霓虹手写启动动画 — DeepSeek Harness (DSH) 桌面插件**

零构建、零外部依赖的标准 DSH Cordis 插件（同时兼容 `desktop` 与 `web` profile）。安装后直接在 DeepSeek Harness 的 **设置 →「反重力启动动画」** 中可视化自定义欢迎文字、字体样式与字号大小，并自动适配宿主应用启动窗口尺寸。

---

## ✨ 核心特性

1. **内置可视化设置界面（设置 →「反重力启动动画」）**
   - **欢迎文字内容**：首次安装默认显示 `Welcome Antigravity`，可在设置中自由改为任意英文、中文、数字与符号。
   - **字体样式**：提供 6 种视觉风格卡片（Apple 霓虹连笔矢量、艺术书法体、极简无衬线、优雅衬线体、极客等宽体、自定义本机字体）。
   - **字号大小**：支持 `40px ~ 160px` 滑块与快捷档位（小 / 标准 / 大 / 特大）实时调节。
   - **Antigravity 彩色渐变 Logo 与同心涟漪**：基于官方 Antigravity Logo 精确描边轮廓与黄→绿→红→蓝多维径向渐变渲染，附带 7 层同心弧形涟漪扩散转场。
   - **嵌入式实时预览 + 当前窗口完整预览**：修改文字、字体或字号时，设置面板顶部的自适应画布即时刷新；点击「在当前窗口完整预览」可直接在宿主当前窗口内完整重播。
2. **严格宿主尺寸自适应（禁止强制全屏）**
   - 启动画布始终挂载在宿主应用的启动页面视口内（`width: 100%; height: 100%`），**不调用任何 `requestFullscreen()` 或强制修改窗口尺寸**。
   - 基于 `ResizeObserver` 与 `computeAdaptiveMetrics()` 动态计算安全区边距与 1:1 等比缩放：无论宿主窗口为标准桌面、紧凑小窗、竖屏分栏还是超宽扁窗，文字、光弧与 Antigravity Logo 均自动收敛在安全区内，**零裁切、零拉伸、零比例错位**。
3. **无侵入、可热卸载、防黑屏自愈**
   - 配置原子持久化至 `$DSH_HOME/dsh-antigravity-welcome-splash.json`，与蓝鲸版插件完全隔离不冲突。
   - 所有自定义路由均经过 DSH `connection.requestRejection` 信任栅栏校验。

---

## 🚀 安装到 DeepSeek Harness Desktop

> 安装前请先**完全退出 DeepSeek Harness Desktop**。

### 方式 1：从 GitHub 一键直接安装（最推荐，无需克隆仓库）

```bash
dsh plugin --profile desktop add https://raw.githubusercontent.com/Shimoxi2008/ai-app-welcome-splash/main/dsh-antigravity-welcome-splash/dsh-antigravity-welcome-splash-1.0.0.tgz
```

### 方式 2：克隆仓库后使用内置一键安装脚本（Windows）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

如需安装到 `web` profile：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -Profile web
```

### 卸载

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

---

## 🧪 测试与本地预览

```bash
npm test
```

在线多尺寸自适应预览：https://shimoxi2008.github.io/ai-app-welcome-splash/dsh-antigravity-welcome-splash/preview/
