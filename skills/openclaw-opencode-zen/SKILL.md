---
name: openclaw-opencode-zen
description: 为 OpenClaw 配置 OpenCode Zen 自定义模型提供商
license: MIT
---

# OpenClaw 配置 OpenCode Zen 自定义 Provider

当需要自定义配置 OpenCode Zen 模型提供商时使用。

## 问题症状

- 使用 `opencode/minimax-m2.5-free` 报 API 限流
- 需要明确指定 baseUrl

## 解决方案

在 `models.providers` 中添加自定义配置:

```json
{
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
          {"id": "minimax-m2.1", "name": "MiniMax M2.1"}
        ]
      }
    }
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "zen/minimax-m2.5-free"
      }
    }
  }
}
```

## 配置字段说明

- `baseUrl`: API 端点 (https://opencode.ai/zen/v1)
- `apiKey`: 使用环境变量 `${OPENCODE_API_KEY}`
- `api`: 协议类型 (openai-completions 或 anthropic-messages)
- `models`: 可用模型列表

## 免费模型

| Model ID | 名称 |
|----------|------|
| minimax-m2.5-free | MiniMax M2.5 免费版 |
| big-pickle | Big Pickle 免费版 |
| gpt-5-nano | GPT-5 Nano 免费版 |

## 测试 API

```bash
curl -s -X POST "https://opencode.ai/zen/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENCODE_API_KEY" \
  -d '{"model": "minimax-m2.5-free", "messages": [{"role": "user", "content": "hi"}], "max_tokens": 10}'
```

## 查看已加载的模型

```bash
openclaw models list
```

## 切换模型

```bash
openclaw config set agents.defaults.model.primary "zen/minimax-m2.5-free"
# 然后重启 gateway
```
