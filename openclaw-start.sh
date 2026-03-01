#!/bin/bash
# OpenClaw 快速启动脚本
# 使用方法: bash openclaw-start.sh

export NODE_OPTIONS="-r /root/hijack.js"

# 如果没有传入 API KEY，尝试从配置文件读取
if [ -z "$OPENCODE_API_KEY" ] && [ -f ~/.openclaw/openclaw.json ]; then
    echo "从配置文件读取 API Key..."
fi

# 杀掉旧进程
pkill -f openclaw-gateway 2>/dev/null || true
sleep 2

# 启动
echo "启动 OpenClaw Gateway..."
nohup openclaw gateway > /tmp/openclaw.log 2>&1 &

sleep 15

# 检查
if curl -s http://127.0.0.1:18789/health | grep -q "openclaw"; then
    echo "Gateway 启动成功!"
    echo "访问地址: http://127.0.0.1:18789"
else
    echo "检查日志: tail -f /tmp/openclaw.log"
fi
