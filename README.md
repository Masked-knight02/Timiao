# Timiao · 时喵 🐱

> **时喵（Timiao）** 是经典可爱桌面倒计时软件 [Easy Cat Timer](https://github.com/xujiangjiang/Easy-Cat-Timer) 的 **macOS 原生复刻版**。
> 完整还原原版的窗口尺寸、手写数字字体、两只猫咪悬停探头与拉绳咬绳动效、全套音效以及右下角异形猫咪提醒弹窗，并针对 macOS 深度打造**极致轻量化、极低内存占用、顶部状态栏常驻收纳**与**桌面任意拖动**体验。

---

## ✨ 功能特色

- **🐱 100% 复刻原版尺寸、动效与音效**
  - 精确还原 `394 × 344` 圆角白底卡片（含柔光阴影外框 `434 × 384`）与手写数字字体 `MaybeCuteFont`
  - **小黄猫（左）**：鼠标悬停 `0.25s` 四次方缓动（`QuarticEase`）探头、拉绳 `0.35s` 垂落并以 `2s` 正弦缓动轻摆，点击嘴巴闭口咬绳即可 **暂停 / 继续**
  - **小黑猫（右）**：同样具备丝滑探头与轻摆拉绳交互，点击嘴巴即可 **重置** 返回时间设定界面
  - 完整保留原版全部音效（`CatUp 01~03`、`CatDown 01~03`、`DefaultButtonDown/Up`、`AddOrLessNumber`、`Complete` 完成提示音）并支持 0~100 音量滑块与中英双语切换
- **📌 macOS 顶部状态栏常驻 & 桌面自由拖动**
  - 常驻 macOS 顶部菜单栏，倒计时运行/暂停时实时显示剩余时间，空闲时仅显示极简矢量猫咪图标
  - **左键点击状态栏图标**：一键在「桌面浮窗」与「收纳到状态栏」之间切换（窗口右上角 `-` 按钮也可直接收纳到状态栏）
  - **右键点击状态栏图标**：快捷菜单支持「停靠到状态栏下方」「窗口居中」「始终置顶」「暂停/继续」「重置」「退出」
  - 浮窗支持按住窗口空白处**任意自由拖动**，随时放在顺手的位置
- **🔔 异形猫咪倒计时完成弹窗**
  - 倒计时归零后，屏幕右下角以 `0.35s` `SineEase` 滑出原版探头猫咪通知卡片并播放完成提示音乐，结束后自动滑出关闭
- **⌨️ 贴心细节交互**
  - 时间设定界面支持直接键盘输入数字、**鼠标滚轮/触控板滚动微调**、**长按上下箭头连发加减**（0.75s 后每 0.2s 触发）以及 **按回车键（Return）一键开始**

---

## 🛠️ macOS 技术栈选型与轻量化内存设计

原版 Easy Cat Timer 使用 Windows 平台专属的 **C# + WPF (.NET Framework)** 开发。迁移到 macOS 时，综合包体大小、内存占用与系统融合度，选用 **纯原生 Swift + AppKit + SwiftUI + AVFoundation** 方案：

| 方案 | 安装包体积 | 运行内存 | 状态栏 / 无边框窗口 | 结论 |
| :--- | :--- | :--- | :--- | :--- |
| **Swift + AppKit + SwiftUI（本项目）** | **3.3 MB（压缩包 2.7 MB，二进制仅 296 KB）** | **实测仅 ~12 MB 物理内存（`footprint`）** | 原生 `NSStatusItem` + `NSPanel`，零延迟 | ✅ **首选** |
| Electron | ~150 MB+ | 150–300 MB | 需常驻 Chromium 进程 | ❌ 过重 |
| Tauri | ~10–20 MB | 60–120 MB | 仍需常驻 WebKit 渲染进程 | ⚠️ 次选 |

### 极致省内存优化策略
1. **收纳状态栏自动卸载视图树**：当窗口隐藏收纳到顶部状态栏时，立即卸载 `NSHostingView` 释放 Retina 渲染显存/内存纹理，并清空 `NSCache` 图片缓存；再次点击状态栏图标瞬间重建，肉眼无感。
2. **音频按需播放、播完即回收**：不将 11 份 `.wav` 音频常驻内存，使用 `AVAudioPlayer` 按需流式播放并在 `audioPlayerDidFinishPlaying` 回调中立即释放播放器与 CoreAudio 缓冲区；同时仅打包 `Volume1.0` 音源并动态调节硬件音量，资源体积比原版减少近 70%。
3. **0% 空闲 CPU 占用**：拉绳 60fps 轻摆驱动仅在鼠标悬停猫咪时启动，移开即销毁；倒计时主定时器使用 1 秒粒度 + `tolerance = 0.05` 启用 macOS Timer Coalescing 节能合并，并以绝对时间戳锚定防止休眠漂移。
4. **矢量状态栏图标 + Accessory 模式**：顶部菜单栏小猫图标由 `NSBezierPath` 实时矢量绘制（<1 KB），配合 `LSUIElement = true` 不占用 Dock 栏空间。

---

## 🏗️ 开发架构（核心引擎 → 视图交互 → 系统集成）

本软件为纯本地单机桌面工具，无远程服务端后端；客户端内部采用 **「先核心业务层（引擎），再前端视图层（UI），最后系统集成」** 的分层架构：

```text
Timiao/
├── Package.swift                              # Swift Package 配置（零第三方依赖）
├── scripts/
│   └── build_app.sh                           # 一键编译 Release 并打包 dist/Timiao.app 与 .zip
├── Sources/Timiao/
│   ├── Core/                                  # 【核心层 / 后端逻辑】
│   │   ├── ResourceLoader.swift               # 资源定位、NSCache 图片缓存、CoreText 手写字体注册
│   │   ├── AudioSystem.swift                  # AVFoundation 按需音效播放与自动内存回收
│   │   └── AppState.swift                     # 状态机、防漂移倒计时引擎、UserDefaults 持久化
│   ├── UI/                                    # 【视图层 / 前端交互与动效】
│   │   ├── CuteControls.swift                 # Q 弹缩放按钮、音量滑块、支持滚轮/键盘的数字输入框
│   │   ├── ClockAndPausedViews.swift          # 超大倒计时数字视图 & 暂停遮罩视图
│   │   ├── CatViews.swift                     # 小黄猫 & 小黑猫探头、拉绳轻摆、咬绳闭嘴动画
│   │   ├── TimingView.swift                   # 时间设定界面（黄/灰双卡片 + 长按连发）
│   │   ├── SettingOverlayView.swift           # 设置浮层（音量调节、中英文切换、关于面板）
│   │   ├── MainCardView.swift                 # 394×344 主卡片与 6 层 Z 序合成
│   │   └── NotificationWindowController.swift # 右下角 490×141 异形猫咪滑入滑出提醒窗
│   ├── App/                                   # 【macOS 系统集成】
│   │   ├── AppDelegate.swift                  # NSStatusItem 状态栏、自由拖动浮窗、低内存收纳
│   │   └── main.swift                         # 应用入口
│   └── Resources/                             # 原版美术图片、手写字体与 1.0 音量 WAV 音效
└── web/
    ├── index.html                             # 入口跳转页
    └── download/
        ├── index.html                         # 仿原版风格的 Timiao 下载宣传页（支持中英切换）
        ├── style.css                          # 响应式样式与猫咪悬停预览动效
        └── assets/                            # 下载页所需静态资源
```

---

## 🚀 本地编译与运行

### 环境要求
- macOS 13.0 (Ventura) 及以上
- Xcode 15+（Swift 5.9+）

### 一键编译并打包 `.app`

```bash
git clone https://github.com/Masked-knight02/Meowly-.git Timiao
cd Timiao
chmod +x scripts/build_app.sh
./scripts/build_app.sh
```

构建完成后会在 `dist/` 目录生成：
- `dist/Timiao.app`（可直接拖入 `/Applications` 应用程序文件夹运行）
- `dist/Timiao-macOS-v1.0.0.zip`（可直接用于发布分发）

启动应用：
```bash
open dist/Timiao.app
```

### 预览下载宣传页
直接用浏览器打开 `web/download/index.html` 即可查看（也可直接部署到 GitHub Pages）。

---

## 🙏 致谢

- 致敬原作者 **絮大王 / 瓜指导** 的开源项目 [xujiangjiang/Easy-Cat-Timer](https://github.com/xujiangjiang/Easy-Cat-Timer)，本项目完整保留并致敬原版两只可爱猫咪的美术、手写字体与治愈音效设计。
