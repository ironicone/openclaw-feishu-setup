#!/bin/bash
# OpenClaw 一键安装配置脚本 (Termux + 飞书 + OpenCode Zen)
# 使用方法: bash openclaw-setup.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== OpenClaw 一键安装配置脚本 ===${NC}"

# 检查是否在 Termux 环境中
if [ ! -d "/data/data/com.termux" ] && [ ! -d "/root/proot-distro" ]; then
    echo -e "${YELLOW}提示: 检测到可能不在 Termux 环境中，继续执行...${NC}"
fi

# ==================== 第一步: 环境准备 ====================
echo -e "${GREEN}[1/6] 检查并安装 Node.js 22...${NC}"

if ! command -v node &> /dev/null || [ "$(node -v | cut -d'v' -f2 | cut -d'.' -f1)" -lt 22 ]; then
    apt-get update && apt-get install -y curl
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
    apt-get install -y nodejs
else
    echo "Node.js 已安装: $(node -v)"
fi

# ==================== 第二步: 安装 OpenClaw ====================
echo -e "${GREEN}[2/6] 安装 OpenClaw...${NC}"

npm install -g openclaw@latest

# ==================== 第三步: 修复 Android 网络问题 ====================
echo -e "${GREEN}[3/6] 修复 Android 网络接口问题...${NC}"

# 创建 hijack 脚本
cat > /root/hijack.js << 'EOF'
const os = require('os');
os.networkInterfaces = () => ({});
EOF

# 添加到 bashrc
if ! grep -q 'hijack.js' ~/.bashrc 2>/dev/null; then
    echo 'export NODE_OPTIONS="-r /root/hijack.js"' >> ~/.bashrc
fi

echo "网络修复完成"

# ==================== 第四步: 配置飞书机器人 ====================
echo -e "${GREEN}[4/6] 配置飞书机器人...${NC}"

read -p "请输入飞书 App ID (cli_xxx): " FEISHU_APP_ID
read -p "请输入飞书 App Secret: " FEISHU_APP_SECRET
read -p "请输入 OpenCode Zen API Key: " OPENCODE_API_KEY

# 创建配置目录
mkdir -p ~/.openclaw

# 写入配置文件
cat > ~/.openclaw/openclaw.json << EOF
{
  "meta": {
    "lastTouchedVersion": "2026.2.26",
    "lastTouchedAt": "$(date -u +"%Y-%m-%dT%H:%M:%S.%3Z")"
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "zen/minimax-m2.5-free"
      },
      "compaction": {
        "mode": "safeguard"
      }
    }
  },
  "commands": {
    "native": "auto",
    "nativeSkills": "auto",
    "restart": true,
    "ownerDisplay": "raw"
  },
  "channels": {
    "feishu": {
      "appId": "$FEISHU_APP_ID",
      "appSecret": "$FEISHU_APP_SECRET",
      "connectionMode": "websocket",
      "dmPolicy": "pairing"
    }
  },
  "gateway": {
    "mode": "local",
    "auth": {
      "mode": "token",
      "token": "$(openssl rand -hex 20 2>/dev/null || head -c 40 /dev/urandom | xxd -p)"
    }
  },
  "models": {
    "mode": "merge",
    "providers": {
      "zen": {
        "baseUrl": "https://opencode.ai/zen/v1",
        "apiKey": "\${OPENCODE_API_KEY}",
        "api": "openai-completions",
        "models": [
          {
            "id": "minimax-m2.5-free",
            "name": "MiniMax M2.5 Free"
          },
          {
            "id": "big-pickle",
            "name": "Big Pickle"
          }
        ]
      }
    }
  },
  "plugins": {
    "entries": {
      "feishu": {
        "enabled": true
      }
    }
  }
}
EOF

# 设置安全权限
chmod 600 ~/.openclaw/openclaw.json

echo -e "${GREEN}飞书配置完成!${NC}"

# ==================== 第五步: 安装飞书插件 ====================
echo -e "${GREEN}[5/6] 安装飞书插件...${NC}"

export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="$OPENCODE_API_KEY"

openclaw plugins install @openclaw/feishu 2>/dev/null || true
openclaw plugins enable @openclaw/feishu 2>/dev/null || true

# ==================== 第六步: 启动 Gateway ====================
echo -e "${GREEN}[6/6] 启动 Gateway...${NC}"

# 杀掉旧进程
pkill -f openclaw-gateway 2>/dev/null || true
sleep 2

# 启动 Gateway
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="$OPENCODE_API_KEY"

nohup openclaw gateway > /tmp/openclaw.log 2>&1 &
sleep 20

# 检查是否启动成功
if curl -s http://127.0.0.1:18789/health | grep -q "openclaw"; then
    echo -e "${GREEN}Gateway 启动成功!${NC}"
else
    echo -e "${YELLOW}Gateway 可能正在启动，请检查日志${NC}"
fi

# ==================== 完成 ====================
echo ""
echo -e "${GREEN}=== 安装配置完成! ===${NC}"
echo ""
echo "访问控制台: http://127.0.0.1:18789"
echo ""
echo "常用命令:"
echo "  启动 Gateway: export NODE_OPTIONS='-r /root/hijack.js' && export OPENCODE_API_KEY='$OPENCODE_API_KEY' && openclaw gateway"
echo "  查看状态: openclaw status"
echo "  查看日志: tail -f /tmp/openclaw.log"
echo ""
echo "飞书配对:"
echo "  1. 在飞书中给机器人发消息"
echo "  2. 会收到配对码"
echo "  3. 运行: openclaw pairing approve feishu <配对码>"
echo ""
