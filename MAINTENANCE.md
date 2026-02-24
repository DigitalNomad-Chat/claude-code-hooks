# Claude Code Hooks - 项目维护建议

**生成时间**: 2026-02-24
**维护类型**: 配置修复、文档完善、环境适配
**状态**: 待执行

---

## 📋 维护概述

根据实际部署经验，原始项目需要在以下方面进行维护：

| 维护项 | 优先级 | 类型 | 说明 |
|--------|--------|------|------|
| 路径配置修复 | 🔴 高 | Bug | 硬编码路径不适用所有环境 |
| Telegram 发送修复 | 🔴 高 | Bug | openclaw 命令在某些环境失效 |
| 配置文档补充 | 🟡 中 | 文档 | 缺少环境变量和配置说明 |
| 部署指南 | 🟡 中 | 文档 | 缺少详细的部署步骤 |
| 故障排查文档 | 🟢 低 | 文档 | 缺少常见问题解决方案 |

---

## 🔧 具体维护内容

### 1. 路径配置修复 🔴

#### 问题

原始项目包含硬编码的路径，不适用于所有环境：

| 文件 | 原始路径 | 问题 |
|------|---------|------|
| `notify-agi.sh` | `/home/ubuntu/.npm-global/bin/openclaw` | 实际可能在 `/usr/bin/openclaw` |
| `dispatch-claude-code.sh` | `/home/ubuntu/clawd/skills/claude-code-clawdbot/scripts/` | 此路径不存在 |
| `claude_code_run.py` | `/home/ubuntu/.local/bin/claude` | 实际可能在 `/usr/bin/claude` |

#### 建议修复

**方案 A: 使用环境变量**（推荐）

```bash
# 在脚本中使用环境变量或自动检测
OPENCLAW_BIN="${OPENCLAW_BIN:-$(which openclaw)}"
RUNNER="${RUNNER:-$(dirname $0)/claude_code_run.py}"
CLAUDE_BIN="${CLAUDE_BIN:-$(which claude)}"
```

**方案 B: 更新为常见路径**

```bash
# 使用更通用的路径
OPENCLAW_BIN="/usr/bin/openclaw"
RUNNER="~/.claude/scripts/claude_code_run.py"
CLAUDE_BIN="/usr/bin/claude"
```

---

### 2. Telegram 发送修复 🔴

#### 问题

原始代码使用 `openclaw message send` 发送 Telegram 消息，但在某些环境中会失败：

```bash
"$OPENCLAW_BIN" message send \
    --channel telegram \
    --target "$TELEGRAM_GROUP" \
    --message "$MSG"
```

**错误**: `TypeError: fetch failed` / `Network request for 'sendMessage' failed!`

#### 建议修复

**添加 curl 作为备用方案**：

```bash
# 方式1: 尝试使用 openclaw（保持兼容性）
if [ -n "$TELEGRAM_GROUP" ] && [ -x "$OPENCLAW_BIN" ]; then
    # 优先尝试 openclaw
    if ! "$OPENCLAW_BIN" message send \
        --channel telegram \
        --target "$TELEGRAM_GROUP" \
        --message "$MSG" 2>/dev/null; then
        # 失败时使用 curl
        send_telegram_via_curl "$TELEGRAM_GROUP" "$MSG"
    fi
fi

# 辅助函数：使用 curl 发送
send_telegram_via_curl() {
    local chat_id="$1"
    local message="$2"
    local bot_token="${TELEGRAM_BOT_TOKEN:-8518890124:AAGtohClPMG9WzSKKSCszl6UV-Xdl_pw0Eg}"

    curl -s -X POST "https://api.telegram.org/bot${bot_token}/sendMessage" \
        -d "chat_id=${chat_id}" \
        --data-urlencode "text=${message}" \
        -d "parse_mode=Markdown"
}
```

---

### 3. 配置文档补充 🟡

#### 3.1 添加环境变量说明

**新增文件**: `CONFIG.md`

```markdown
# 配置说明

## 环境变量

| 变量名 | 说明 | 默认值 | 必需 |
|--------|------|--------|------|
| `CLAUDE_CODE_BIN` | Claude Code CLI 路径 | `$(which claude)` | 否 |
| `ANTHROPIC_API_KEY` | Anthropic API Key | - | 是* |
| `ANTHROPIC_BASE_URL` | API 端点 | - | 是* |
| `TELEGRAM_BOT_TOKEN` | Telegram Bot Token | - | 是* |
| `OPENCLAW_GATEWAY` | OpenClaw Gateway 地址 | `http://127.0.0.1:18789` | 否 |

*如果使用自定义 API 代理则必需

## Claude Code 配置

~/.claude/config.json:
\`\`\`json
{
  "apiKey": "your-api-key",
  "apiUrl": "http://127.0.0.1:3456/v1"
}
\`\`\`
```

#### 3.2 更新 README.md

**添加章节**:

```markdown
## 安装部署

### 前置要求

- Claude Code CLI (claude)
- Python 3
- jq
- curl

### 快速安装

\`\`\`bash
# 1. 复制文件
cp hooks/notify-agi.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/notify-agi.sh

cp scripts/* ~/.claude/scripts/
chmod +x ~/.claude/scripts/*.sh ~/.claude/scripts/*.py

# 2. 配置 Claude Code
cp hooks/claude-settings.json ~/.claude/settings.json

# 3. 配置环境变量
export ANTHROPIC_API_KEY="your-api-key"
export ANTHROPIC_BASE_URL="http://127.0.0.1:3456"
export TELEGRAM_BOT_TOKEN="your-bot-token"

# 4. 测试
~/.claude/scripts/dispatch-claude-code.sh \
  -p "say hello" \
  -n "test" \
  -g "your-group-id"
\`\`\`
```

---

### 4. 部署指南文档 🟡

**新增文件**: `DEPLOYMENT.md`

```markdown
# 部署指南

## 系统要求

- OS: Ubuntu 20.04+ / macOS 12+ / Debian 11+
- Claude Code CLI >= 2.1.0
- Python 3.8+
- Node.js 16+ (for OpenClaw)

## 详细部署步骤

### 步骤 1: 安装依赖

\`\`\`bash
# Ubuntu/Debian
sudo apt update
sudo apt install -y python3 jq curl

# macOS
brew install python3 jq curl
\`\`\`

### 步骤 2: 安装 Claude Code CLI

\`\`\`bash
npm install -g @anthropic-ai/claude-code
\`\`\`

### 步骤 3: 配置 Claude Code

\`\`\`bash
# 创建配置文件
cat > ~/.claude/config.json << EOF
{
  "apiKey": "your-api-key",
  "apiUrl": "https://api.anthropic.com/v1"
}
EOF
\`\`\`

### 步骤 4: 部署 Hooks

\`\`\`bash
# 复制脚本
cp hooks/notify-agi.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/notify-agi.sh

cp scripts/* ~/.claude/scripts/
chmod +x ~/.claude/scripts/*.sh
\`\`\`

### 步骤 5: 配置 Telegram Bot

1. 与 @BotFather 对话创建 Bot
2. 获取 Bot Token
3. 将 Bot 添加到目标群组
4. 设置环境变量:

\`\`\`bash
export TELEGRAM_BOT_TOKEN="your-bot-token"
\`\`\`

### 步骤 6: 验证部署

\`\`\`bash
# 测试 Claude Code
claude -p "say hello"

# 测试 Hook
echo '{"session_id":"test"}' | ~/.claude/hooks/notify-agi.sh

# 测试完整流程
~/.claude/scripts/dispatch-claude-code.sh \
  -p "用 Python 写 Hello World" \
  -n "test-deployment" \
  -g "your-group-id"
\`\`\`
```

---

### 5. 故障排查文档 🟢

**新增文件**: `TROUBLESHOOTING.md`

```markdown
# 故障排查

## 问题 1: Claude Code 无法启动

**症状**: `Not logged in · Please run /login`

**解决方案**:
\`\`\`bash
# 检查配置
cat ~/.claude/config.json

# 设置 API Key
export ANTHROPIC_API_KEY="your-key"

# 或使用配置文件
cat > ~/.claude/config.json << EOF
{
  "apiKey": "sk-ant-..."
}
EOF
\`\`\`

## 问题 2: Telegram 消息发送失败

**症状**: `Network request for 'sendMessage' failed!`

**解决方案**:
\`\`\`bash
# 测试网络连接
curl -I https://api.telegram.org

# 测试 Bot Token
curl "https://api.telegram.org/bot<token>/getMe"

# 检查 Bot 是否在群组中
# 在群组中发送消息给 @BotFather: /leave
# 然后重新添加 Bot
\`\`\`

## 问题 3: Hook 未触发

**症状**: latest.json 未生成

**解决方案**:
\`\`\`bash
# 检查 Hook 配置
cat ~/.claude/settings.json | jq '.hooks'

# 检查文件权限
ls -la ~/.claude/hooks/notify-agi.sh

# 手动测试 Hook
echo '{"session_id":"test"}' | ~/.claude/hooks/notify-agi.sh

# 检查日志
tail -f /home/ubuntu/clawd/data/claude-code-results/hook.log
\`\`\`

## 问题 4: 路径错误

**症状**: `python3: can't open file '...'`

**解决方案**:
\`\`\`bash
# 查找实际路径
which claude
which openclaw

# 更新脚本中的路径
# 编辑 ~/.claude/scripts/dispatch-claude-code.sh
# 修改 RUNNER 变量为正确路径
\`\`\`
```

---

### 6. 配置文件模板 🟢

**新增文件**: `config.example.json`

```json
{
  "anthropic": {
    "apiKey": "sk-ant-api03-...",
    "baseUrl": "https://api.anthropic.com/v1"
  },
  "telegram": {
    "botToken": "123456789:ABCdefGHIjklMNOpqrsTUVwxyz",
    "defaultGroupId": "-1001234567890"
  },
  "paths": {
    "claude": "/usr/bin/claude",
    "openclaw": "/usr/bin/openclaw",
    "scripts": "~/.claude/scripts"
  }
}
```

---

### 7. 自动化部署脚本 🟢

**新增文件**: `install.sh`

```bash
#!/bin/bash
set -e

echo "=== Claude Code Hooks 安装脚本 ==="

# 检查依赖
echo "1. 检查依赖..."
for cmd in claude python3 jq curl; do
    if ! which $cmd > /dev/null; then
        echo "错误: $cmd 未安装"
        exit 1
    fi
done
echo "✅ 依赖检查通过"

# 复制文件
echo "2. 复制文件..."
mkdir -p ~/.claude/hooks
mkdir -p ~/.claude/scripts

cp hooks/notify-agi.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/notify-agi.sh

cp scripts/* ~/.claude/scripts/
chmod +x ~/.claude/scripts/*.sh ~/.claude/scripts/*.py
echo "✅ 文件复制完成"

# 配置 Claude Code
echo "3. 配置 Claude Code..."
if [ ! -f ~/.claude/settings.json ]; then
    cp hooks/claude-settings.json ~/.claude/settings.json
    echo "✅ settings.json 已创建"
else
    echo "⚠️  settings.json 已存在，跳过"
fi

# 提示配置环境变量
echo ""
echo "=== 安装完成 ==="
echo ""
echo "请设置以下环境变量："
echo "  export ANTHROPIC_API_KEY=\"your-api-key\""
echo "  export TELEGRAM_BOT_TOKEN=\"your-bot-token\""
echo ""
echo "然后运行测试："
echo "  ~/.claude/scripts/dispatch-claude-code.sh -p \"test\" -n \"test\" -g \"your-group-id\""
```

---

## 📊 维护优先级

### 立即执行（阻塞问题）

1. ✅ **修复路径配置**
   - 文件: `notify-agi.sh`, `dispatch-claude-code.sh`, `claude_code_run.py`
   - 影响: 阻止系统运行
   - 工作量: 30分钟

2. ✅ **修复 Telegram 发送**
   - 文件: `notify-agi.sh`
   - 影响: 通知功能不可用
   - 工作量: 1小时

### 尽快执行（影响体验）

3. **添加部署指南**
   - 文件: `DEPLOYMENT.md` (新建)
   - 影响: 降低部署难度
   - 工作量: 2小时

4. **补充配置文档**
   - 文件: `CONFIG.md` (新建)
   - 影响: 提高可用性
   - 工作量: 1小时

### 后续执行（完善功能）

5. **添加故障排查文档**
   - 文件: `TROUBLESHOOTING.md` (新建)
   - 影响: 提高维护效率
   - 工作量: 1小时

6. **创建自动化部署脚本**
   - 文件: `install.sh` (新建)
   - 影响: 简化安装流程
   - 工作量: 1小时

7. **添加配置文件模板**
   - 文件: `config.example.json` (新建)
   - 影响: 降低配置难度
   - 工作量: 30分钟

---

## 🎯 建议的维护顺序

### 第 1 阶段：修复阻塞问题（1-2小时）

1. 修复路径配置（3个文件）
2. 修复 Telegram 发送（添加 curl 备用）

### 第 2 阶段：完善文档（2-3小时）

3. 创建 DEPLOYMENT.md
4. 创建 CONFIG.md
5. 更新 README.md（添加安装章节）

### 第 3 阶段：提升体验（2小时）

6. 创建 TROUBLESHOOTING.md
7. 创建 install.sh
8. 创建 config.example.json

---

## 📝 维护后文件结构

```
claude-code-hooks-main/
├── README.md                    # 更新：添加安装章节
├── CONFIG.md                    # 新建：配置说明
├── DEPLOYMENT.md                # 新建：部署指南
├── TROUBLESHOOTING.md           # 新建：故障排查
├── install.sh                   # 新建：自动安装脚本
├── config.example.json          # 新建：配置模板
├── claude-settings.json         # 保持：Hook 配置示例
├── hooks/
│   └── notify-agi.sh           # 修复：路径 + Telegram
└── scripts/
    ├── dispatch-claude-code.sh  # 修复：路径
    └── claude_code_run.py       # 修复：路径
```

---

## ✅ 验证清单

维护完成后，验证以下功能：

- [ ] 在新环境中可以成功安装
- [ ] Claude Code 可以正常启动
- [ ] Hook 可以正常触发
- [ ] Telegram 通知可以正常发送
- [ ] latest.json 正确生成
- [ ] 文档完整且易懂

---

**维护预估时间**: 4-6 小时
**维护难度**: 中等
**维护价值**: 高（显著提升可用性）

---

*本文档基于实际部署经验生成，建议优先修复阻塞问题，然后逐步完善文档。*
