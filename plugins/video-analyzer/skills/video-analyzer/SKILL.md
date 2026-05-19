---
name: video-analyzer
description: 从视频中提取用户想要的内容。支持会议纪要、教学/培训总结、产品演示分析和自定义提取，适用于当前 Codex 环境。
---

# Video Analyzer

在 Codex 中分析视频并输出结构化结果。优先复用仓库里现有的分析模板与模式说明：

- 共享流水线说明：`../../../../video-analyzer/SKILL.md`
- 会议模式：`../../../../video-analyzer/references/meeting-mode.md`
- 教学模式：`../../../../video-analyzer/references/training-mode.md`
- 产品模式：`../../../../video-analyzer/references/product-mode.md`
- 自定义模式：`../../../../video-analyzer/references/custom-mode.md`

## 何时使用

当用户提到以下意图时启用此 skill：

- 分析视频
- 提取视频内容
- 视频总结
- 会议纪要
- 视频转文档
- 总结教学视频

即使用户没有直接说“视频”，只要上下文里有视频文件，且目标是从中提取信息，也应使用本 skill。

## Codex 使用方式

1. 先确认目标模式：
   - 会议、纪要、行动项 -> `meeting`
   - 教学、培训、课程、知识点 -> `training`
   - 产品、demo、功能、user journey -> `product`
   - 其他明确提取目标 -> `custom`
2. 若用户目标模糊，例如“分析这个视频”，先追问希望提取什么。
3. 打开上面对应的 reference 文件，按其中的提炼重点和 HTML 模板组织输出。

## 前置依赖

尽量先检查这些命令是否可用，不可用时再引导安装：

- `peepshow`
- `ffmpeg`
- `ffprobe`
- `whisper-cli`

如果当前环境没有图像理解能力，按主 skill 中的约定改用可用的图像理解工具。

## 推荐执行流程

1. 用 `ffprobe` 检查视频时长与大小。
2. 按 `../../../../video-analyzer/SKILL.md` 中的时长表选择 `--fps` 和 `--max`。
3. 用 `peepshow` 抽帧并转录，优先输出 JSON。
4. 保存转录文本和 SRT。
5. 先基于转录过滤无关时间段，再决定是否进入图像分析。
6. 若保留帧数大于 0，分两轮分析关键帧；若为 0，走纯转录模式。
7. 依据对应 reference 模板生成完整 HTML 报告，并输出相关转录文件。

## Codex 里的实用约定

- 优先把最终结果写到当前工作目录，默认输出 `<标题>.html`
- 如需截图资源，放在 `screenshots/` 目录
- 输出尽量使用中文
- 如果依赖缺失、视频过长或转录失败，要明确告诉用户卡在哪一步

## 说明

这个 Codex skill 主要提供入口与兼容层；分析策略、模式模板和报告结构仍以仓库根目录 `video-analyzer/` 下的文档为准，这样 Claude Code 和 Codex 共用一份核心设计。
