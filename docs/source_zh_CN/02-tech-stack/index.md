# 技术选型指南

本文总结 **Qing Audio** 研发范围内的实用技术选型原则，覆盖已公开发布的项目（`QQ Manager`、`QQ Host`、`QQ ChainScope`、`QQ Super Compression Series`、`QQ Lyric Cue`、`Qing Access`）以及正在重构分发的 **QQ-Daddy**。

## 1. 桌面端与管理界面

| 场景 | 推荐技术栈 | 理由 |
| --- | --- | --- |
| 跨平台安装器 / 软件目录客户端 | **Qt 6 / C++**（`Qing Access`） | 原生性能、体积小、支持深浅色主题与 CLI 自动化，无需 Python 运行时。 |
| 零依赖本地配置 / 功能管理器 | **Python 3 标准库 HTTP 服务 + 静态 HTML/JS** | 兼容任意系统 Python（`3.9+` 至 `3.15+`），无 Tk ABI 问题、无需外部 wheel 或 CDN；仅绑定 `127.0.0.1` 并强制校验 CSRF。 |
| 原生 macOS/Windows 产品管理器 | **原生 / Swift / C#**（`QQ Manager`） | 深度对接系统安装包（`.pkg` / `.dmg` / Windows 安装包），分开检查本体与分轨资源更新。 |

**经验法则：** 不要把*下载器、更新器或功能管理器*耦合进它负责安装的重型 ML 或 GUI 运行时。

## 2. 音频插件与实时 DSP

| 领域 | 技术选型 | 关键权衡 |
| --- | --- | --- |
| 动态、表头、分析、宿主（`QQ Host`、`QQ ChainScope`、`QQ Super Compression Series`、`QQ Lyric Cue`） | **原生 C++（VST3 / AU + 独立版）** | 确定性低延迟音频线程，无 GC 或解释器开销。 |
| 局域网辅助界面（如 `QQ Lyric Cue` 歌手屏 / 手机查看） | **内嵌本地 Web 服务 / 局域网 HTTP** | 乐手/歌手免安装，局域网手机平板直接打开。 |
| 离线工程解析 | **标准库 XML / 结构化解析器** | 只读、安全，无需加载完整 DAW 或原生 SDK。 |

## 3. 打包、架构拆分与大文件资源

来自 **QQ-Daddy** 分发重构的经验：

1. **分离易变与稳定资源：** 应用本体与 UI 留在高频更新仓库，把 GB 级 ML 模型、分轨运行时与 GPU 包拆分到独立的持久化仓库。
2. **拆分 `arm64` 与 `x86_64`：** 按架构分别发布，避免把两份原生运行时打包进同一个压缩包（即使尚未去除共享权重也能减小约 18–20%，纯运行时可省约 50%）。
3. **优先 netinstall + 可选镜像：** 默认从官方上游拉取 Python 与依赖包，提供显式 `--cn` 选项切换清华 TUNA PyPI、Python 镜像与 `hf-mirror.com`，并对所有下载文件强制执行 **fail-closed SHA-256 校验**。
4. **安装包格式匹配更新器：** 免 `sudo` 自动安装优先使用 `zip` + `.app`；系统级插件安装使用 `.pkg` / `.dmg`。

## 4. Python ML 与可热插拔音高识别后端

较新的 Python 版本（如 `3.15`）往往缺少部分 ML 包的预编译 wheel（例如 `onnxruntime`、`python-rtmidi` 与 `diffq`）。与其将整款软件锁死在单一运行时，不如采用可热插拔设计：

| 方案 | 模式 | 依赖 / 运行时 | 适用场景 | Python `3.15+` 兼容 |
| --- | --- | --- | --- | --- |
| **Basic Pitch ONNX**（`nmp.onnx`） | 多声部 + 弯音 | `onnxruntime` | 超小体积离线音频转 MIDI（`0.22 MiB`） | 通过隔离的 `cp311` 子进程运行 |
| **`librosa.pyin`** | 单声部 F0 | `librosa`、`numpy`、`scipy` | 零模型纯 DSP 回退方案 | 有预编译 wheel |
| **`torchcrepe` / `RMVPE` / `FCPE`** | 单声部 F0 | `torch`、`torchaudio` | 顺滑的人声 / 独奏音高追踪 | 有预编译 wheel（新版 `torch`） |
| **CoreML CLI（Swift / ANE）** | 多声部 / F0 | 原生 `.mlpackage` 可执行文件 | Apple Silicon 高速端侧推理 | 零 Python ML 依赖 |
| **MT3 / YourMT3+** | 多乐器 | 重型 Transformer（`torch`） | 复杂编曲 / 混音转录 | 可选 GPU / 子进程扩展包 |

**设计模式：** 统一输出规范化的音符事件 JSON（`pitch_midi`、`start_sec`、`end_sec`、`velocity`、`confidence`、可选 `pitch_bend[]`），将重型或旧 ABI 引擎作为**可替换的子进程或 CLI** 调用。

## 5. CI 构建机与发布分发

| 任务类型 | Runner 选择 | 说明 |
| --- | --- | --- |
| 文档（Sphinx/Furo）、索引校验、纯 Python 测试 | **`ubuntu-latest`** | 快速、免费、环境可复现。 |
| 原生 macOS `arm64` 构建与测试 | **自托管 macOS ARM64** | 复用本地 Apple Silicon 工具链；直接上传至公开 Release 仓库，不占用 Artifact 配额。 |
| 旧版 `x86_64` macOS 构建 | **Rosetta / 独立 `x86_64` 节点** | 保持架构任务解耦；缺少交叉编译 SDK 时优雅跳过。 |
| 公开发布 | **独立的公开 `*-Release` 仓库** | 隔离私有源码与公开下载；跨仓库上传 token 仅存放在 GitHub Actions Secrets 中。 |

## 6. 快速决策表

- 需要**实时音频线程安全性**？→ **原生 C++**（VST3/AU）。
- 需要**小体积跨平台 GUI 且不依赖 Python**？→ **Qt 6 / C++**。
- 需要**不随 Python 升级而崩溃的配置/功能管理器**？→ **Python 标准库本地 Web UI**。
- 需要**依赖容易断裂的 AI/ML 推理**？→ **JSON 契约隔离的可选子进程 / 原生 CLI**。
- 需要**国内外都稳定快速的下载体验**？→ **默认官方上游 + 可选镜像开关 + 强制 SHA-256 校验**。
