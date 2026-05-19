# Silicon Review Marketplace

面向 `Claude Code`、`Codex` 以及其他 agent / copilot 类工具的视频内容提取与分析仓库。

当前核心插件是 [`video-analyzer`](./video-analyzer/)，用于从视频中提取会议纪要、教学总结、产品演示分析和自定义结构化结论。

## 可用插件

| 插件 | 分类 | 描述 | 适用场景 | 运行依赖 |
|------|------|------|----------|----------|
| [video-analyzer](./video-analyzer/) | 视频分析 | 从视频中提取用户想要的内容，支持会议纪要、教学总结、产品分析及自定义模式 | 会议录制提取决策和行动项、教学视频提取知识点、产品演示提取功能模块、任意视频自定义提取 | [peepshow](https://github.com/anthropics/peepshow)（抽帧/音频导出）、图像理解能力、`ffmpeg`/`ffprobe`、[whisper.cpp](https://github.com/ggerganov/whisper.cpp) `whisper-cli` |

## 安装与使用

### 在 Claude Code 中使用

1. 添加 marketplace：

```text
/plugin marketplace add gaoboy/silicon-review-marketplace
```

2. 安装插件：

```text
/plugin install video-analyzer@silicon-review-marketplace
```

也可以手动编辑 `~/.claude/settings.json`：

```json
{
  "marketplaces": [
    {
      "name": "silicon-review-marketplace",
      "source": {
        "source": "github",
        "repo": "gaoboy/silicon-review-marketplace"
      }
    }
  ]
}
```

### 在 Codex 中使用

本仓库已包含 Codex 可识别的本地 marketplace 结构：

- marketplace: `.agents/plugins/marketplace.json`
- plugin: `plugins/video-analyzer/.codex-plugin/plugin.json`
- skill: `plugins/video-analyzer/skills/video-analyzer/SKILL.md`

在本机 Codex 中接入时，通常只需要：

1. 把仓库克隆到本地
2. 在 Codex 配置中把仓库根目录注册为 local marketplace
3. 启用 `video-analyzer@silicon-review-marketplace`

Codex 侧会复用仓库里原有的模式文档：

- `video-analyzer/SKILL.md`
- `video-analyzer/references/meeting-mode.md`
- `video-analyzer/references/training-mode.md`
- `video-analyzer/references/product-mode.md`
- `video-analyzer/references/custom-mode.md`

### 在 GitHub Copilot / 其他 agent 工具中使用

这类工具目前没有统一的 marketplace / plugin 规范，因此建议采用“仓库文档 + 本地脚本”的方式接入。

推荐用法：

1. 让工具读取以下核心文档：
   - `video-analyzer/SKILL.md`
   - `video-analyzer/references/*.md`
2. 使用本地脚本跑预处理：
   - `scripts/invoke-video-analyzer.ps1`
3. 把视频路径、现成 transcript、抽帧目录、输出目录一起交给 agent 分析

适合这类工具的典型提示词：

- “请基于 `video-analyzer/SKILL.md` 的流程分析这个视频。”
- “请读取 transcript 和 peepshow 抽帧结果，生成会议纪要。”
- “请审查这个高管会议视频是否适合发布，并指出硬伤和优化点。”

## 依赖

建议本机具备以下依赖：

- `peepshow`
- `ffmpeg`
- `ffprobe`
- `whisper-cli`
- 可用的图像理解能力

在 Windows / Codex 场景下，如果 `peepshow.cmd` 不能直接运行，可以直接调用：

```text
node C:\Program Files\nodejs\node_modules\peepshow\dist\cli.js
```

## 本地测试

仓库中提供了一个 Windows 友好的启动脚本：

- `scripts/invoke-video-analyzer.ps1`

示例：

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\invoke-video-analyzer.ps1" `
  -VideoPath "D:\path\to\video.mp4" `
  -TranscriptPath "D:\path\to\transcript.txt" `
  -OutputDir ".\data\peepshow-test"
```

如果你希望直接走 `whisper.cpp` 转录，也可以传 `-ModelPath`：

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\invoke-video-analyzer.ps1" `
  -VideoPath "D:\path\to\video.mp4" `
  -ModelPath "D:\path\to\ggml-large-v3-turbo.bin" `
  -OutputDir ".\data\peepshow-test"
```

## 仓库维护建议

### 1. 新增对 Codex / Copilot 等工具的安装与使用说明

后续新增 skill 或插件时，建议 README 里始终写清三层信息：

1. `Claude Code` 如何安装
2. `Codex` 如何接入本地 marketplace / plugin
3. `GitHub Copilot` 或其他 agent 工具如何通过“文档 + 脚本 + prompt”方式使用

推荐做法是：

- 保持 `video-analyzer/SKILL.md` 作为“共享分析规范”
- 在 `plugins/` 下维护 Codex 兼容层
- 在 `scripts/` 下提供跨工具可复用的本地执行脚本

### 2. 不跟踪本地处理结果文件

本仓库已经通过 `.gitignore` 忽略本地视频处理产物，例如：

- `data/peepshow-*`
- 抽帧图片 `frame_*.jpg`
- 生成音频 `audio.m4a`
- 本地生成的 `report.html`
- 本地生成的 transcript / subtitle 文件

建议原则：

- 保留“样例输入素材”时，手动挑选后再提交
- 默认不要提交本地运行产生的中间产物和结果目录
- 如果需要保留 demo 输出，单独建一个明确命名、经过筛选的样例目录

## 许可

MIT License — 详见 [LICENSE](LICENSE)
