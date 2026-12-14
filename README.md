<div align="center">

<img src="Sources/Timiao/Resources/Image/Icon/AppIcon.png" width="110" alt="Timiao App Icon" />
&nbsp;&nbsp;&nbsp;
<img src="Sources/Timiao/Resources/Image/Icon/Logo.png" width="118" alt="Timiao Logo" />

# Timiao · 时喵

**超轻量级 macOS 原生桌面 / 状态栏猫咪倒计时器**

[![macOS](https://img.shields.io/badge/macOS-13.0%2B-black?logo=apple)](https://github.com/Masked-knight02/Timiao/releases/latest)
[![Arch](https://img.shields.io/badge/Arch-Apple%20Silicon%20%26%20Intel-ffcd2f?labelColor=4a463c)](https://github.com/Masked-knight02/Timiao/releases/latest)
[![Swift](https://img.shields.io/badge/Swift-Native%20AppKit%20%2B%20SwiftUI-F05138?logo=swift&logoColor=white)](Package.swift)
[![Release](https://img.shields.io/github/v/release/Masked-knight02/Timiao?color=ffcd2f&labelColor=4a463c)](https://github.com/Masked-knight02/Timiao/releases/latest)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[**官网下载页**](https://timiao.pages.dev/) · [**直接下载 macOS 安装包 (.dmg)**](https://github.com/Masked-knight02/Timiao/releases/download/v1.0.0/Timiao-macOS-v1.0.0.dmg) · [**下载压缩包 (.zip)**](https://github.com/Masked-knight02/Timiao/releases/download/v1.0.0/Timiao-macOS-v1.0.0.zip) · [**Releases**](https://github.com/Masked-knight02/Timiao/releases)

[**观看第二版宣传片（23 秒，有声）**](https://timiao.pages.dev/download/#promo-film-title) · [下载 MP4](https://raw.githubusercontent.com/Masked-knight02/Timiao/main/web/download/assets/timiao-film-v2.mp4)

</div>

---

> **时喵（Timiao）** 是经典可爱桌面倒计时软件 [Easy Cat Timer](https://github.com/xujiangjiang/Easy-Cat-Timer) 的 **macOS 原生复刻版**。
> 100% 保留原版窗口尺寸、手写数字字体、两只猫咪悬停探头与拉绳咬绳交互动效、全套音效以及右下角异形猫咪提醒弹窗，并针对 macOS 深度打造**极致轻量化、极低内存占用、顶部状态栏常驻收纳**与**桌面任意自由拖动**体验。

---

## 📥 下载与安装（普通用户推荐）

1. 前往 [**Releases 最新版本**](https://github.com/Masked-knight02/Timiao/releases/latest) 或点击下方直链下载（**通用架构 Universal，同时支持 Apple Silicon M1–M4 与 Intel Mac**，需 macOS 13.0+）：
   - 推荐：[`Timiao-macOS-v1.0.0.dmg`](https://github.com/Masked-knight02/Timiao/releases/download/v1.0.0/Timiao-macOS-v1.0.0.dmg) — 双击打开，把 **Timiao** 拖进 **Applications（应用程序）** 文件夹即可。
   - 备用：[`Timiao-macOS-v1.0.0.zip`](https://github.com/Masked-knight02/Timiao/releases/download/v1.0.0/Timiao-macOS-v1.0.0.zip) — 解压后直接拖入应用程序文件夹。

> [!TIP]
> **首次打开若提示「无法验证开发者 / 已损坏」怎么办？**
> 由于本项目为免费开源个人作品，未购买 Apple 付费公证签名。只需任选以下一种方式放行一次即可正常使用：
> - **方式一（推荐，一条命令）**：打开「终端（Terminal）」，执行：
>   ```bash
>   xattr -cr /Applications/Timiao.app
>   ```
> - **方式二（系统设置）**：先双击一次 `Timiao.app`，再前往 **系统设置 → 隐私与安全性 → 滑到最底部点击「仍要打开」**。

---

## ✨ 功能特色

- **🐱 100% 复刻原版尺寸、动效与音效**
  - 精确还原 `394 × 344` 圆角白底卡片（含柔光阴影外框 `434 × 384`）与原作者手写数字字体 `MaybeCuteFont`
  - **小黄猫（左）**：鼠标悬停 `0.25s` 四次方缓动（`QuarticEase`）探头、拉绳 `0.35s` 垂落并以 `2s` 正弦缓动轻摆，点击嘴巴闭口咬绳即可 **暂停 / 继续**
  - **小黑猫（右）**：同样具备丝滑探头与轻摆拉绳交互，点击嘴巴即可 **重置** 返回时间设定界面
  - 完整保留原版全部音效（`CatUp 01~03`、`CatDown 01~03`、`DefaultButtonDown/Up`、`AddOrLessNumber`、`Complete` 完成提示音），支持 0~100 音量调节与中英双语切换
- **📌 macOS 顶部状态栏常驻 & 桌面任意拖动**
  - 常驻 Mac 顶部菜单栏（显示可爱微笑小黄猫图标），倒计时运行/暂停时在状态栏**实时显示剩余时间**
  - **左键点击状态栏图标** 或点击卡片右上角 **`-`**：一键收纳进顶部状态栏（同时自动卸载视图释放内存）或重新呼出
  - **右键点击状态栏图标**：快捷菜单支持「停靠到状态栏下方」「窗口居中」「窗口始终置顶」「暂停/继续」「重置」「退出」
  - **全卡片原生流畅拖动**：按住卡片任意空白区域（甚至数字卡片上按住滑动）即可 120Hz 丝滑拖动到桌面任意位置
- **🔔 异形猫咪倒计时完成弹窗**
  - 倒计时归零后，屏幕右下角以 `0.35s` `SineEase` 滑出原版探头猫咪通知卡片并播放完成提示音乐，结束后自动滑出关闭
- **⌨️ 贴心时间输入体验**
  - 打开即显示 `00:00`，支持直接键盘输入分/秒、`Tab`/左右方向键切换、上下方向键与**鼠标滚轮/触控板滚动微调**、**长按上下箭头连发加减**（0.75s 后每 0.2s 触发）以及 **回车键（Return）一键开始**

---

## ⚡ 极致轻量化与低内存设计

原版 Easy Cat Timer 基于 Windows 专属的 C# WPF。迁移到 macOS 时，为避免 Electron 动辄 150MB+ 体积和 200MB+ 内存，本项目采用**零第三方依赖的纯原生 Swift + AppKit + SwiftUI + AVFoundation** 架构：

| 方案 | 安装包体积 | 物理内存占用（实测 `footprint`） | 系统融合度 |
| :--- | :--- | :--- | :--- |
| **Swift 原生（Timiao）** | **~3.2 MB**（Universal 双架构，压缩包仅 ~2.5 MB） | **展开约 20 MB / 收纳状态栏仅 ~12 MB** | 原生 `NSStatusItem` + `NSPanel`，零延迟 |
| Electron | 150 MB+ | 150–300 MB | 需常驻 Chromium 内核 |
| Tauri | 10–20 MB | 60–120 MB | 仍需常驻 WebKit 渲染进程 |

### 关键省内存优化
1. **收纳状态栏自动释放视图树**：隐藏到状态栏时立即卸载 `NSHostingView` 释放 Retina 渲染显存纹理并清空 `NSCache` 图片缓存；再次呼出瞬时重建，肉眼无感。
2. **音频按需播放、播完即回收**：仅打包 `Volume1.0` 音源并动态调节硬件音量，播放结束即通过 `AVAudioPlayerDelegate` 释放播放器与 CoreAudio 缓冲区。
3. **0% 空闲 CPU**：拉绳 60fps 轻摆驱动仅在鼠标悬停猫咪时创建，移开即销毁；倒计时主定时器启用 `tolerance = 0.05` 节能合并并以绝对时间戳锚定防休眠漂移。

---

## 🏗️ 项目结构

```text
Timiao/
├── Package.swift                              # Swift Package 配置（零第三方依赖）
├── scripts/
│   └── build_app.sh                           # 一键编译 Universal 双架构并打包 .app / .zip / .dmg
├── Sources/Timiao/
│   ├── Core/                                  # 核心业务层
│   │   ├── ResourceLoader.swift               # 资源定位、NSCache 缓存、CoreText 手写字体注册
│   │   ├── AudioSystem.swift                  # AVFoundation 按需音效播放与自动回收
│   │   └── AppState.swift                     # 状态机、防漂移倒计时引擎、UserDefaults 持久化
│   ├── UI/                                    # 交互与动效视图层
│   │   ├── CuteControls.swift                 # 原生拖拽层、Q 弹按钮、音量滑块、恒显数字输入框
│   │   ├── ClockAndPausedViews.swift          # 超大倒计时数字视图 & 暂停遮罩视图
│   │   ├── CatViews.swift                     # 小黄猫 & 小黑猫探头、拉绳轻摆、咬绳闭嘴动画
│   │   ├── TimingView.swift                   # 时间设定界面（黄/灰双卡片 + 长按连发）
│   │   ├── SettingOverlayView.swift           # 设置浮层（音量调节、中英文切换、关于面板）
│   │   ├── MainCardView.swift                 # 394×344 主卡片与 6 层 Z 序合成
│   │   └── NotificationWindowController.swift # 右下角 490×141 异形猫咪滑入滑出提醒窗
│   ├── App/                                   # macOS 系统集成
│   │   ├── AppDelegate.swift                  # NSStatusItem 状态栏、自由拖动浮窗、低内存收纳
│   │   └── main.swift                         # 应用入口
│   └── Resources/                             # 原版美术图片、手写字体、手绘 Timiao Logo 与 WAV 音效
├── web/
│   ├── index.html                             # 入口跳转页
│   └── download/                              # 仿原版风格下载宣传页（已托管至 GitHub Pages）
└── .github/workflows/pages.yml                # GitHub Pages 自动部署工作流
```

---

## 🛠️ 从源码编译

### 环境要求
- macOS 13.0 (Ventura) 及以上
- Xcode 15+（Swift 5.9+）

```bash
git clone https://github.com/Masked-knight02/Timiao.git
cd Timiao
chmod +x scripts/build_app.sh
./scripts/build_app.sh
```

构建完成后会在 `dist/` 目录生成：
- `dist/Timiao.app`（Universal 通用应用包）
- `dist/Timiao-macOS-v1.0.0.dmg`（拖拽安装镜像）
- `dist/Timiao-macOS-v1.0.0.zip`（压缩分发包）

---

## 🙏 致谢

- 致敬原作者 **絮大王 / 瓜指导** 的开源项目 [xujiangjiang/Easy-Cat-Timer](https://github.com/xujiangjiang/Easy-Cat-Timer)，本项目完整保留并致敬原版两只可爱猫咪的美术、手写数字字体与治愈音效设计。
- 本项目基于 [MIT License](LICENSE) 开源。
