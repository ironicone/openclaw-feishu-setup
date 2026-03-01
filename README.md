# OpenClaw + 飞书 + OpenCode Zen 一键配置

在 Termux (Ubuntu) 环境中一键安装配置 OpenClaw，接入飞书机器人，使用 OpenCode Zen 免费模型。

## 功能

- 🚀 一键安装 OpenClaw
- 📱 飞书机器人接入
- 🆓 OpenCode Zen 免费模型 (MiniMax M2.5 Free / Big Pickle)
- 🔧 OpenCode Skills 集成

## 快速开始

### 方式一: 脚本安装

```bash
# 克隆仓库
git clone https://github.com/你的用户名/openclaw-feishu-setup.git
cd openclaw-feishu-setup

# 运行安装脚本
bash openclaw-setup.sh
```

脚本会依次要求输入:
- 飞书 App ID (cli_xxx)
- 飞书 App Secret
- OpenCode Zen API Key

### 方式二: 使用 Skills

将 skills 复制到 OpenCode 配置目录:

```bash
cp -r skills/* ~/.opencode/skills/
```

然后在 OpenCode 中使用:
- `openclaw-termux` - 完整安装流程
- `openclaw-start` - 快速启动
- `openclaw-opencode-zen` - OpenCode Zen 配置

## 目录结构

```
.
├── openclaw-setup.sh     # 一键安装脚本
├── openclaw-start.sh     # 快速启动脚本
├── README.md             # 说明文档
└── skills/               # OpenCode Skills
    ├── openclaw-termux/
    ├── openclaw-start/
    └── openclaw-opencode-zen/
```

## 配置说明

### 飞书机器人

需要获取:
- App ID (cli_xxx)
- App Secret
- 在飞书开放平台配置事件订阅: `im.message`

### OpenCode Zen 模型

免费模型:
- `minimax-m2.5-free` - MiniMax M2.5 免费版
- `big-pickle` - Big Pickle 免费版
- `gpt-5-nano` - GPT-5 Nano 免费版

## 常用命令

```bash
# 启动 Gateway
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="你的APIKey"
openclaw gateway

# 查看状态
openclaw status

# 飞书配对
openclaw pairing approve feishu 配对码
```

## 环境要求

- Node.js >= 22
- Termux + proot-distro (Ubuntu)
- 飞书开发者账号

## License

MIT
