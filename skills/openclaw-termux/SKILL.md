---
name: openclaw-termux-install
description: 在 Termux (Ubuntu) 环境中一键安装配置 OpenClaw + 飞书机器人 + OpenCode Zen 模型
license: MIT
---

# OpenClaw Termux 安装配置

本技能用于在 Termux 的 proot-distro Ubuntu 环境中安装配置 OpenClaw，并接入飞书机器人，使用 OpenCode Zen 作为模型提供商。

## 使用场景

当用户需要:
- 在 Android Termux 上安装 OpenClaw
- 接入飞书机器人
- 使用 OpenCode Zen 免费模型

## 执行步骤

### 1. 环境检查

确保在 Termux 的 Ubuntu 环境中:
```bash
node --version  # 需要 >= 22
```

如需安装 Node.js 22:
```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt install -y nodejs
```

### 2. 安装 OpenClaw

```bash
npm install -g openclaw@latest
```

### 3. 修复 Android 网络问题

创建 hijack 脚本:
```bash
cat > /root/hijack.js << 'EOF'
const os = require('os');
os.networkInterfaces = () => ({});
EOF
```

添加到开机启动:
```bash
echo 'export NODE_OPTIONS="-r /root/hijack.js"' >> ~/.bashrc
```

### 4. 配置飞书机器人

需要获取以下信息:
- 飞书 App ID (cli_xxx)
- 飞书 App Secret
- OpenCode Zen API Key

创建配置文件 `~/.openclaw/openclaw.json`:
```json
{
  "agents": {
    "defaults": {
      "model": {
        "primary": "zen/minimax-m2.5-free"
      }
    }
  },
  "channels": {
    "feishu": {
      "appId": "飞书AppID",
      "appSecret": "飞书AppSecret",
      "connectionMode": "websocket",
      "dmPolicy": "pairing"
    }
  },
  "gateway": {
    "mode": "local"
  },
  "models": {
    "mode": "merge",
    "providers": {
      "zen": {
        "baseUrl": "https://opencode.ai/zen/v1",
        "apiKey": "${OPENCODE_API_KEY}",
        "api": "openai-completions",
        "models": [
          {"id": "minimax-m2.5-free", "name": "MiniMax M2.5 Free"},
          {"id": "big-pickle", "name": "Big Pickle"},
          {"id": "gpt-5-nano", "name": "GPT-5 Nano"}
        ]
      }
    }
  },
  "plugins": {
    "entries": {
      "feishu": {"enabled": true}
    }
  }
}
```

### 5. 安装飞书插件

```bash
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="你的OpenCodeZenAPIKey"
openclaw plugins install @openclaw/feishu
openclaw plugins enable @openclaw/feishu
```

### 6. 启动 Gateway

```bash
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="你的OpenCodeZenAPIKey"
openclaw gateway
```

### 7. 飞书配对

1. 在飞书中给机器人发消息
2. 会收到配对码 (如 L6CE9V6G)
3. 执行配对:
```bash
openclaw pairing approve feishu 配对码
```

## 快速启动命令

日常启动:
```bash
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="你的APIKey"
openclaw gateway
```

查看状态:
```bash
openclaw status
```

## 免费模型列表

- `minimax-m2.5-free` - MiniMax M2.5 免费版
- `big-pickle` - Big Pickle 免费版
- `gpt-5-nano` - GPT-5 Nano 免费版
