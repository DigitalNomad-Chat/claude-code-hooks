# 配置说明

本文档详细说明 Claude Code Hooks 的所有配置选项。

---

## 📋 目录

- [环境变量](#环境变量)
- [配置文件](#配置文件)
- [路径配置](#路径配置)
- [Telegram 配置](#telegram-配置)
- [Claude Code 配置](#claude-code-配置)
- [Hook 配置](#hook-配置)

---

## 环境变量

### 必需变量

| 变量名 | 类型 | 说明 | 示例 |
|--------|------|------|------|
| `ANTHROPIC_API_KEY` | string | Anthropic API 密钥 | `sk-ant-api03-...` |
| `TELEGRAM_BOT_TOKEN` | string | Telegram Bot 令牌 | `123456789:ABC...` |

### 可选变量

| 变量名 | 类型 | 默认值 | 说明 |
|--------|------|--------|------|
| `ANTHROPIC_BASE_URL` | string | `https://api.anthropic.com/v1` | API 端点 |
| `CLAUDE_CODE_BIN` | string | `$(which claude)` | Claude CLI 路径 |
| `OPENCLAW_GATEWAY` | string | `http://127.0.0.1:18789` | Gateway 地址 |
| `RESULT_DIR` | string | `/home/ubuntu/clawd/data/claude-code-results` | 结果目录 |

### 设置环境变量

**临时设置** (当前会话):
```bash
export ANTHROPIC_API_KEY="sk-ant-api03-..."
export TELEGRAM_BOT_TOKEN="123456789:ABC..."
```

**永久设置** (添加到 `~/.bashrc`):
```bash
echo 'export ANTHROPIC_API_KEY="sk-ant-api03-..."' >> ~/.bashrc
echo 'export TELEGRAM_BOT_TOKEN="123456789:ABC..."' >> ~/.bashrc
source ~/.bashrc
```

---

## 配置文件

### 1. ~/.claude/config.json

Claude Code CLI 配置文件。

**标准配置**:
```json
{
  "apiKey": "sk-ant-api03-...",
  "apiUrl": "https://api.anthropic.com/v1"
}
```

**使用自定义代理**:
```json
{
  "apiKey": "sk-zcf-x-ccr",
  "apiUrl": "http://127.0.0.1:3456/v1"
}
```

### 2. ~/.claude/settings.json

OpenClaw 配置文件（包含 Hook 配置）。

**最小配置**:
```json
{
  "hooks": {
    "Stop": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }],
    "SessionEnd": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }]
  }
}
```

**完整配置** (包含 Telegram):
```json
{
  "hooks": {
    "Stop": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }],
    "SessionEnd": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }]
  },
  "channels": {
    "telegram": {
      "enabled": true,
      "botToken": "123456789:ABC...",
      "dmPolicy": "pairing",
      "groupPolicy": "open"
    }
  }
}
```

---

## 路径配置

### 自动检测

脚本会自动检测以下路径：

```bash
# Claude Code CLI
CLAUDE_BIN=$(which claude)

# OpenClaw CLI
OPENCLAW_BIN=$(which openclaw)

# 脚本目录
SCRIPT_DIR=$(dirname $0)
```

### 手动配置

如果自动检测失败，可以手动指定：

**notify-agi.sh**:
```bash
OPENCLAW_BIN="/usr/bin/openclaw"
```

**dispatch-claude-code.sh**:
```bash
RUNNER="/root/.claude/scripts/claude_code_run.py"
```

**claude_code_run.py**:
```python
DEFAULT_CLAUDE = "/usr/bin/claude"
```

---

## Telegram 配置

### 创建 Bot

1. 在 Telegram 中搜索 `@BotFather`
2. 发送 `/newbot`
3. 按提示设置:
   - Bot 名称: `My Claude Code Bot`
   - 用户名: `MyClaudeCodeBot` (必须以 `bot` 结尾)
4. 复制 Bot Token

### Bot 配置

**基础配置**:
```bash
# 设置环境变量
export TELEGRAM_BOT_TOKEN="123456789:ABCdefGHIjklMNOpqrsTUVwxyz"
```

**高级选项** (通过 @BotFather):

| 命令 | 说明 |
|------|------|
| `/setjoingroups` | 允许/禁止 Bot 加入群组 |
| `/setprivacy` | 设置 Bot 隐私模式 |
| `/setinline` | 启用内联模式 |
| `/setinlinefeedback` | 启用内联反馈 |

### 群组配置

1. 将 Bot 添加到目标群组
2. (可选) 设置 Bot 为管理员
3. 获取群组 ID:
   - 方法 1: 发送消息给 Bot，查看日志
   - 方法 2: 使用 `@getidsbot`
   - 方法 3: curl 请求 Telegram API

```bash
# 获取群组更新
curl "https://api.telegram.org/bot<token>/getUpdates" | jq '.result[0].message.chat.id'
```

---

## Claude Code 配置

### 权限模式

| 模式 | 说明 | 使用场景 |
|------|------|---------|
| `default` | 默认权限 | 一般任务 |
| `bypassPermissions` | 绕过权限确认 | 自动化脚本 |
| `autoApprove` | 自动批准 | 受信任环境 |

### 工作目录

默认工作目录: `/home/ubuntu/clawd`

自定义工作目录:
```bash
~/.claude/scripts/dispatch-claude-code.sh \
  -p "任务描述" \
  -n "task-name" \
  -w "/path/to/project"
```

### Agent Teams 配置

启用多 Agent 协作:
```bash
~/.claude/scripts/dispatch-claude-code.sh \
  --agent-teams \
  --teammate-mode auto
```

**Teammate 模式**:
- `auto`: 自动选择
- `in-process`: 进程内
- `tmux`: Tmux 会话

---

## Hook 配置

### Stop Hook

在任务完成时触发。

**配置**:
```json
{
  "hooks": {
    "Stop": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }]
  }
}
```

### SessionEnd Hook

在会话结束时触发。

**配置**:
```json
{
  "hooks": {
    "SessionEnd": [{
      "hooks": [{
        "type": "command",
        "command": "~/.claude/hooks/notify-agi.sh",
        "timeout": 10
      }]
    }]
  }
}
```

### 防重复机制

Hook 使用 `.hook-lock` 文件防止重复触发：

- **Lock 文件**: `/home/ubuntu/clawd/data/claude-code-results/.hook-lock`
- **超时时间**: 30 秒
- **行为**: 30 秒内的重复触发自动跳过

---

## 验证配置

### 检查脚本

```bash
# 检查文件权限
ls -la ~/.claude/hooks/notify-agi.sh
ls -la ~/.claude/scripts/dispatch-claude-code.sh

# 检查脚本语法
bash -n ~/.claude/hooks/notify-agi.sh
python3 -m py_compile ~/.claude/scripts/claude_code_run.py
```

### 检查配置

```bash
# 检查 Claude Code 配置
cat ~/.claude/config.json | jq '.'

# 检查 Hook 配置
cat ~/.claude/settings.json | jq '.hooks'

# 检查环境变量
env | grep -E "ANTHROPIC|TELEGRAM"
```

### 测试连接

```bash
# 测试 Anthropic API
curl -I https://api.anthropic.com

# 测试 Telegram API
curl "https://api.telegram.org/bot<token>/getMe"

# 测试 Claude Code
claude -p "say hello"
```

---

## 配置模板

完整配置模板见 `config.example.json`：

```json
{
  "anthropic": {
    "apiKey": "sk-ant-api03-...",
    "baseUrl": "https://api.anthropic.com/v1"
  },
  "telegram": {
    "botToken": "123456789:ABC...",
    "defaultGroupId": "-1001234567890"
  },
  "paths": {
    "claude": "/usr/bin/claude",
    "openclaw": "/usr/bin/openclaw",
    "scripts": "~/.claude/scripts",
    "results": "/home/ubuntu/clawd/data/claude-code-results"
  }
}
```

---

**下一步**: 查看 [DEPLOYMENT.md](DEPLOYMENT.md) 开始部署。
