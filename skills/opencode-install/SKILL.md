---
name: opencode-install
description: 在 Termux (Ubuntu) 环境中安装 OpenCode AI 编程助手
license: MIT
---

# OpenCode 安装 (Termux + Ubuntu)

本技能用于在 Termux 的 proot-distro Ubuntu 环境中安装 OpenCode。

## 使用场景

当用户需要:
- 在 Android Termux 上安装 OpenCode
- 了解 OpenCode 基本配置
- 使用 OpenCode Zen 免费模型

## 执行步骤

### 1. 安装 OpenCode

```bash
# 方式一: 官方安装脚本 (推荐)
curl -fsSL https://opencode.ai/install | bash

# 方式二: npm 安装
npm install -g opencode-ai

# 方式三: bun 安装
bun install -g opencode-ai
```

### 2. 验证安装

```bash
opencode --version
```

### 3. 首次配置

```bash
# 启动 OpenCode
opencode

# 在 TUI 中使用 /init 初始化
/init

# 查看可用模型
/models
```

### 4. 配置文件 (可选)

创建 `~/.config/opencode/opencode.json`:

```json
{
  "model": "opencode/minimax-m2.5-free"
}
```

## OpenCode Zen 免费模型

| 模型 | 说明 |
|------|------|
| minimax-m2.5-free | MiniMax M2.5 免费版 |
| big-pickle | Big Pickle 免费版 |
| gpt-5-nano | GPT-5 Nano 免费版 |

## 常用命令

```bash
opencode                    # 启动 TUI
opencode --help            # 查看帮助
/models                    # 查看可用模型
/model opencode/minimax-m2.5-free  # 切换模型
```

## OpenCode Skills

安装完成后，可以添加自定义 Skills:

```bash
mkdir -p ~/.config/opencode/skills
# 将 SKILL.md 文件放入对应目录
```

## 相关链接

- 官网: https://opencode.ai
- 文档: https://opencode.ai/docs
- GitHub: https://github.com/anomalyco/opencode
