---
name: openclaw-start
description: 快速启动 OpenClaw Gateway (需要先完成安装配置)
license: MIT
---

# OpenClaw 快速启动

已安装 OpenClaw 后，快速启动 Gateway 的命令。

## 执行命令

```bash
export NODE_OPTIONS="-r /root/hijack.js"
export OPENCODE_API_KEY="你的OpenCodeZenAPIKey"
openclaw gateway
```

## 常用操作

### 查看状态
```bash
openclaw status
```

### 查看飞书通道
```bash
openclaw channels list
```

### 查看日志
```bash
tail -f /tmp/openclaw/openclaw-$(date +%Y-%m-%d).log
```

### 重启 Gateway
```bash
pkill -f openclaw-gateway
sleep 2
openclaw gateway
```

### 飞书配对
```bash
openclaw pairing approve feishu 配对码
```

## 访问地址

- 控制台: http://127.0.0.1:18789
- WebSocket: ws://127.0.0.1:18789
