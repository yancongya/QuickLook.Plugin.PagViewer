# QuickLook.Plugin.PagViewer

<p align="center">
  <img src="docs/assets/latest/logo.png" width="96" height="96" alt="PagViewer logo">
</p>

<p align="center">
  <a href="https://github.com/yancongya/QuickLook.Plugin.PagViewer/releases"><img src="https://img.shields.io/github/v/release/yancongya/QuickLook.Plugin.PagViewer?label=release" alt="Release"></a>
  <a href="https://github.com/yancongya/QuickLook.Plugin.PagViewer/actions/workflows/build.yml"><img src="https://github.com/yancongya/QuickLook.Plugin.PagViewer/actions/workflows/build.yml/badge.svg?branch=master" alt="Build"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/yancongya/QuickLook.Plugin.PagViewer?label=license" alt="License"></a>
  <img src="https://img.shields.io/badge/QuickLook-4.x-4a6fa5" alt="QuickLook 4.x">
  <img src="https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078d4" alt="Windows 10 | 11">
  <img src="https://img.shields.io/badge/WebView2-libpag%20WASM-005ad9" alt="WebView2 · libpag WASM">
</p>

<p align="center"><a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a></p>

用于预览 **PAG（Portable Animated Graphics）** 动画文件的 [QuickLook](https://github.com/QL-Win/QuickLook) 插件，面板基于 WebView2，使用 [libpag](https://github.com/Tencent/libpag) WebAssembly 引擎实时渲染。在线介绍页：https://yancongya.github.io/QuickLook.Plugin.PagViewer/

## 相关仓库

| 仓库 | 说明 |
| --- | --- |
| [quicklook-plugin-ship](https://github.com/yancongya/quicklook-plugin-ship) | 插件族开发与发布规范（Agent Skill）：打包、Release 说明、CI、宿主冒烟测试 |
| [QuickLook.Plugin.SvgaViewer](https://github.com/yancongya/QuickLook.Plugin.SvgaViewer) | SVGA 动画预览插件 |
| [QuickLook.Plugin.AlphaVideoViewer](https://github.com/yancongya/QuickLook.Plugin.AlphaVideoViewer) | Alpha 透明视频预览插件 |
| [QuickLook.Plugin.GalaceanEffectsViewer](https://github.com/yancongya/QuickLook.Plugin.GalaceanEffectsViewer) | Galacean Effects 场景预览插件 |
| [QuickLook.Plugin.MotionViewer](https://github.com/yancongya/QuickLook.Plugin.MotionViewer) | PAG / SVGA / Alpha Video / Galacean Effects 四格式聚合预览插件 |
| [QuickLook.Plugin.PluginManager](https://github.com/yancongya/QuickLook.Plugin.PluginManager) | QuickLook 数据目录插件管理器 |
| [QuickLook](https://github.com/QL-Win/QuickLook) | QuickLook 官方宿主 |

> 开发与发版请配合全局 [quicklook-plugin-ship](https://github.com/yancongya/quicklook-plugin-ship) Agent Skill 使用：通过 `skilldo install --url https://github.com/yancongya/quicklook-plugin-ship` 安装，本地开发可用 `skilldo track-local` 指向本地仓库；本仓库不内嵌 Skill 副本。

## 功能特性

- **PAG 播放**：libpag WebAssembly 实时渲染，自动循环，支持播放/暂停、逐帧步进、进度条跳转、音量/静音、循环开关与控制栏自动隐藏
- **文件结构与图层检查器**（`F`）：可排序表格、实时过滤、语义类型徽章、画布点击选中图层，以及可编辑图层的文本/图片实时替换预览
- **信息与性能面板**（`L`）：显示尺寸、时长、FPS、图层数、渲染压力和帧耗时波形，面板可拖拽、缩放、双击复位
- **渲染与调试选项**：缓存/视频开关、缓存缩放、最大帧率、播放速度、缩放模式、时间拉伸模式、释放缓存，并在进度条和文件结构面板中显示 AE 时间轴标记
- **画布与背景**：`Ctrl` + 滚轮缩放（0.1x–5x）、拖拽平移、双击复位、棋盘格/白色/黑色/自定义背景、点击背景拖动窗口
- **导出与剪贴板**：将当前帧保存为 PNG 到 PAG 文件旁；按 `Ctrl+C` 复制原始 PAG 文件
- **原生 WPF 外壳**：单色旋转 Loading 指示器、适配 QuickLook 明暗主题、中英双语界面

## 界面预览

以下实拍截图由 `Scripts/capture-screenshots.ps1` 驱动真实 WPF/WebView2 面板自动生成（1000×700 逻辑视口、2× 输出，`PAG_LOGO.pag`）。演示视频为实机录制。

https://github.com/user-attachments/assets/022e882c-8733-42f8-812f-e8d6c5fdd309

| 播放与时间轴 | 文件信息与性能 | 文件结构 |
| --- | --- | --- |
| ![播放与时间轴](docs/assets/real-playback.zh.png) | ![文件信息与性能](docs/assets/real-info.zh.png) | ![文件结构](docs/assets/real-structure.zh.png) |

## 安装

1. 从 [Releases](https://github.com/yancongya/QuickLook.Plugin.PagViewer/releases) 下载 `QuickLook.Plugin.PagViewer.qlplugin`
2. 确保 QuickLook 正在运行
3. 选中下载的 `.qlplugin` 文件，按空格键预览
4. 点击「安装 / Click here to install this plugin」交给官方安装器
5. 重启 QuickLook

## 使用方法

1. 在资源管理器中选中 `.pag` 文件
2. 按空格键；文件带有有效 `PAG` 文件头时，PagViewer 会打开预览面板
3. 在面板中播放、检查结构或导出当前帧

| 操作 | 方式 |
| --- | --- |
| 播放 / 暂停 | `Space` 或播放按钮 |
| 逐帧步进 | `←` / `→` 或上一帧/下一帧按钮 |
| 跳转 | 点击/拖拽进度条（AE 标记可点击） |
| 信息与性能面板 | `L` 或信息按钮 |
| 文件结构与图层检查器 | `F` 或结构按钮 |
| 渲染与调试选项 | 控制栏的选项按钮 |
| 缩放 | `Ctrl` + 鼠标滚轮（0.1x–5x） |
| 平移 / 复位画布 | 拖拽画布 / 双击画布 |
| 保存当前帧 | 保存 PNG 按钮（写到 PAG 文件旁） |
| 复制原文件 | `Ctrl+C` |
| 背景选择 | 点击背景按钮循环切换（默认/棋盘格/白/黑）；长按约 450ms 或右键打开色板 |
| 音量 / 静音 | 音量滑块、鼠标滚轮或静音按钮 |

## 注意事项

- **路由边界**：只处理文件头前三字节为 `PAG` 的 `.pag` 文件；目录和其他文件类型不接管
- **运行依赖**：内嵌播放器依赖 WebView2 Runtime 与 WebGL；实际渲染性能取决于本机 GPU 和 WebView2 版本
- **PNG 导出**：当前帧保存在源 PAG 文件旁边，因此该目录需要可写
- **可编辑图层预览**：结构面板中的文本/图片替换只修改当前预览，用于检查效果，不会写回 PAG 文件
- **PAG 标记**：PAG 文件图层上携带的标记（如 After Effects 图层标记）会同时显示为进度条上的黄色小菱形，以及文件结构面板顶部的独立可折叠“标记”分类，每行显示注释和开始时间；悬停显示注释和时间，点击标记行或小菱形即可跳转到对应时间点。文件结构搜索框也会同时过滤标记。After Effects 的合成级标记不会被 libpag 导出器写入 PAG 文件，因此无法显示
- **界面语言**：跟随系统语言自动切换中文/英文

## 系统要求

- Windows 10/11
- [QuickLook](https://github.com/QL-Win/QuickLook) 4.x
- [WebView2 Runtime](https://developer.microsoft.com/zh-cn/microsoft-edge/webview2/)（Windows 10/11 通常已预装）

## 从源码构建

```powershell
git clone https://github.com/yancongya/QuickLook.Plugin.PagViewer.git
cd QuickLook.Plugin.PagViewer
dotnet build -c Release
powershell -ExecutionPolicy Bypass -File Scripts/build.ps1
```

产出 `QuickLook.Plugin.PagViewer.qlplugin`。`Samples/` 中提供来自 libpag 官方资源的 PAG 示例文件，可用于手动预览检查。

## 项目结构

```
├── MotionCore/                     # 共享核心同步快照（manifest.json 校验，请勿手改）
├── MotionModule.targets            # 独立版与聚合版共用的模块编译声明
├── Plugin.cs                       # PAG 格式模块（.pag + PAG 文件头）与独立版入口（Priority 0）
├── PagViewerPanel.xaml(.cs)        # libpag 播放适配面板
├── Native/                         # P/Invoke 桩代码
├── Resources/Web/                  # libpag Web SDK 与 pag-player.html 格式适配界面
├── Samples/                        # 手动测试用 PAG 示例文件
├── Translations.config             # 中英文翻译
├── Scripts/                        # build.ps1 / update-version.ps1
└── docs/                           # 落地页与 docs/assets 资源
```

### 共用核心与维护方式

本仓库只维护 PAG 格式业务：`Plugin.cs` 中的 `Format` 负责 `.pag` 扩展名、`PAG` 文件头识别和独立版入口（Priority 0），`PagViewerPanel` 与 `Resources/Web` 负责 libpag 播放适配、格式专属界面与运行库。

公共 WPF 外壳、WebView2 生命周期、消息桥接、导出、界面语言、公共播放控件、背景交互、性能采样和通用 Web 布局/交互统一维护在 `quicklook-plugin-ship` Skill 的共享核心（`core/Shared`），并通过 `sync-motion-core.py` 同步为本仓库的 `MotionCore/` 快照（带 `manifest.json` 哈希校验）。请不要手改 `MotionCore/`；公共改动应回到共享核心完成并同步，再分别验证和构建独立版与聚合版。

同系列的 [QuickLook.Plugin.MotionViewer](https://github.com/yancongya/QuickLook.Plugin.MotionViewer) 是四格式聚合预览插件（Priority 101，带格式接管菜单），复用同一套共享核心与四个格式模块。在总工作区中，`scripts/build-motion.ps1` 会先自动同步核心快照，再通过 `sync-motion-modules.py` 把共享核心与四个格式模块同步到 `QuickLook.Plugin.MotionViewer/` 的聚合快照后构建总预览插件；因此共享核心修复和本仓库的格式业务更新会在总预览插件下一次构建时自动进入聚合版。独立插件保留自己的 Priority 和安装包，分别发布。

## 反馈

有问题或建议请直接开 [Issue](https://github.com/yancongya/QuickLook.Plugin.PagViewer/issues)，中文或 English 均可。

## 更新日志

见 [CHANGELOG.md](CHANGELOG.md)

## 版权与许可

- [QuickLook](https://github.com/QL-Win/QuickLook) by QL-Win
- [libpag](https://github.com/Tencent/libpag) by Tencent
- 界面设计参考 QuickLook 官方插件（VideoViewer、ImageViewer）
- License: [GPL-3.0](LICENSE)