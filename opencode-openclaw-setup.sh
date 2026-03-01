#!/bin/bash
# OpenCode + OpenClaw 一键安装配置脚本 (Termux + 飞书 + OpenCode Zen)
# 使用方法: bash opencode-openclaw-setup.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== OpenCode + OpenClaw 一键安装配置脚本 ===${NC}"

# 检查是否在 Termux/proot 环境中
if [ ! -d "/data/data/com.termux" ] && [ ! -d "/root/proot-distro" ]; then
    echo -e "${YELLOW}提示: 检测到可能不在 Termux 环境中，继续执行...${NC}"
fi

# ==================== 第一步: 安装 OpenCode ====================
echo -e "${GREEN}[1/7] 安装 OpenCode...${NC}"

if command -v opencode &> /dev/null; then
    echo "OpenCode 已安装: $(opencode --version)"
else
    # 使用官方安装脚本
    curl -fsSL https://opencode.ai/install | bash
    
    # 验证安装
    if command -v opencode &> /dev/null; then
        echo -e "${GREEN}OpenCode 安装成功!${NC}"
    else
        # 备用: npm 安装
        npm install -g opencode-ai
    fi
fi

# ==================== 第二步: 环境准备 ====================
echo -e "${GREEN}[2/7] 检查并安装 Node.js 22...${NC}"

if ! command -v node &> /dev/null || [ "$(node -v | cut -d'v' -f2 | cut -d'.' -f1)" -lt 22 ]; then
    apt-get update && apt-get install -y curl
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
    apt-get install -y nodejs
else
    echo "Node.js 已安装: $(node -v)"
fi

# ==================== 第三步: 安装 OpenClaw ====================
echo -e "${GREEN}[3/7] 安装 OpenClaw...${NC}"

npm install -g openclaw@latest

# ==================== 第四步: 修复 Android 网络问题 ====================
echo -e "${GREEN}[4/7] 修复 Android 网络接口问题...${NC}"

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

# ==================== 第五步: 配置飞书机器人 ====================
echo -e "${GREEN}[5/7] 配置飞书机器人...${NC}"

read -p "请输入飞书 App ID (cli_xxx): " FEISHU_APP_ID
read -p "请输入飞书 App Secret: " FEISHU_APP_SECRET
read -p "请输入 OpenCode Zen API Key: " OPENCODE_API_KEY

# 创建配置目录
mkdir -p ~/.openclaw

# 写入 OpenClaw 配置文件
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

# 配置 OpenCode (可选)
echo -e "${GREEN}配置 OpenCode...${NC}"

# 创建 OpenCode 配置目录
mkdir -p ~/.config/opencode

# OpenCode 配置文件 (使用 OpenCode Zen)
cat > ~/.config/opencode/opencode.json << EOF
{
  "model": "opencode/minimax-m2.5-free"
}
EOF

echo -e "${GREEN}飞书配置完成!${NC}"

# ==================== 第六步: 安装飞书插件 ====================
echo -e "${GREEN}[6/7] 安装飞书插件...${NC}"

export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="$OPENCODE_API_KEY"

openclaw plugins install @openclaw/feishu 2>/dev/null || true
openclaw plugins enable @openclaw/feishu 2>/dev/null || true

# ==================== 第七步: 启动 Gateway ====================
echo -e "${GREEN}[7/7] 启动 Gateway...${NC}"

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
echo "========== OpenCode =========="
echo "启动 OpenCode: opencode"
echo "查看可用模型: /models"
echo ""
echo "========== OpenClaw Gateway =========="
echo "访问控制台: http://127.0.0.1:18789"
echo ""
echo "启动 Gateway: export NODE_OPTIONS='-r /root/hijack.js' && export OPENCODE_API_KEY='$OPENCODE_API_KEY' && openclaw gateway"
echo ""
echo "========== 飞书配对 =========="
echo "1. 在飞书中给机器人发消息"
echo "2. 会收到配对码"
echo "3. 运行: openclaw pairing approve feishu <配对码>"
echo ""
