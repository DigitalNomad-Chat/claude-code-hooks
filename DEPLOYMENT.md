# Claude Code Hooks - 快速部署指南

**适用版本**: 1.0.0
**更新时间**: 2026-02-24
**部署难度**: 中等

---

## 🚀 5 分钟快速部署

### 前置要求

- ✅ Claude Code CLI 已安装 (`claude --version`)
- ✅ Python 3 (`python3 --version`)
- ✅ jq (`jq --version`)
- ✅ curl (`curl --version`)

### 快速安装

```bash
# 1. 进入项目目录
cd claude-code-hooks-main

# 2. 运行安装脚本
bash install.sh

# 3. 配置环境变量
export ANTHROPIC_API_KEY="your-api-key"
export TELEGRAM_BOT_TOKEN="your-bot-token"

# 4. 测试
~/.claude/scripts/dispatch-claude-code.sh \
  -p "say hello" \
  -n "test" \
  -g "-1003595599679"
```

---

## 📋 详细部署步骤

### 步骤 1: 安装依赖

**Ubuntu/Debian**:
```bash
sudo apt update
sudo apt install -y python3 jq curl npm

# 安装 Claude Code CLI
npm install -g @anthropic-ai/claude-code
```

**macOS**:
```bash
brew install python3 jq curl npm
npm install -g @anthropic-ai/claude-code
```

### 步骤 2: 配置 Claude Code

```bash
# 创建配置文件
cat > ~/.claude/config.json << 'EOF'
{
  "apiKey": "your-api-key",
  "apiUrl": "https://api.anthropic.com/v1"
}
EOF
```

**或使用自定义代理**:
```bash
cat > ~/.claude/config.json << 'EOF'
{
  "apiKey": "sk-zcf-x-ccr",
  "apiUrl": "http://127.0.0.1:3456/v1"
}
EOF
```

### 步骤 3: 部署 Hook 脚本

```bash
# 复制文件
mkdir -p ~/.claude/hooks ~/.claude/scripts

cp hooks/notify-agi.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/notify-agi.sh

cp scripts/* ~/.claude/scripts/
chmod +x ~/.claude/scripts/*.sh ~/.claude/scripts/*.py
```

### 步骤 4: 配置 Stop Hook

```bash
# 复制配置文件
cp hooks/claude-settings.json ~/.claude/settings.json

# 或手动添加到现有配置
cat ~/.claude/settings.json
```

### 步骤 5: 配置 Telegram

1. **创建 Bot**:
   - 在 Telegram 中搜索 `@BotFather`
   - 发送 `/newbot`
   - 按提示设置 Bot 名称和用户名
   - 复制 Bot Token

2. **添加 Bot 到群组**:
   - 将 Bot 添加到目标群组
   - 设置 Bot 为管理员（可选）

3. **配置环境变量**:
```bash
export TELEGRAM_BOT_TOKEN="your-bot-token-here"
```

### 步骤 6: 验证部署

```bash
# 测试 Claude Code
claude -p "say hello"

# 测试 Hook
echo '{"session_id":"test"}' | ~/.claude/hooks/notify-agi.sh

# 测试完整流程
~/.claude/scripts/dispatch-claude-code.sh \
  -p "用 Python 写一个 Hello World 函数" \
  -n "hello-world" \
  -g "-1003595599679"
```

---

## 🔧 配置说明

### 环境变量

| 变量名 | 说明 | 示例 |
|--------|------|------|
| `ANTHROPIC_API_KEY` | Anthropic API Key | `sk-ant-api03-...` |
| `ANTHROPIC_BASE_URL` | API 端点（可选） | `http://127.0.0.1:3456` |
| `TELEGRAM_BOT_TOKEN` | Telegram Bot Token | `123456789:ABC...` |

### 结果目录

任务结果保存在: `/home/ubuntu/clawd/data/claude-code-results/`

| 文件 | 说明 |
|------|------|
| `latest.json` | 最新任务结果 |
| `task-meta.json` | 当前任务元数据 |
| `task-output.txt` | 任务输出内容 |
| `pending-wake.json` | 待 AGI 处理的任务 |
| `hook.log` | Hook 执行日志 |

---

## 🧪 测试命令

### 基础测试

```bash
# 简单任务
~/.claude/scripts/dispatch-claude-code.sh \
  -p "say hello" \
  -n "test-1" \
  -g "-1003595599679"
```

### 代码生成

```bash
# Python 任务
~/.claude/scripts/dispatch-claude-code.sh \
  -p "用 Python 写一个计算斐波那契数列的函数" \
  -n "fibonacci" \
  -g "-1003595599679"
```

### Agent Teams

```bash
# 复杂任务（多 Agent）
~/.claude/scripts/dispatch-claude-code.sh \
  -p "分析这个项目的架构" \
  -n "architecture-analysis" \
  -g "-1003595599679" \
  --agent-teams \
  --teammate-mode auto
```

---

## ⚠️ 常见问题

### Q1: Claude Code 提示 "Not logged in"

**解决方案**:
```bash
# 检查配置
cat ~/.claude/config.json

# 设置 API Key
export ANTHROPIC_API_KEY="sk-ant-api03-..."
```

### Q2: Telegram 消息发送失败

**解决方案**:
```bash
# 测试网络
curl -I https://api.telegram.org

# 测试 Bot Token
curl "https://api.telegram.org/bot<token>/getMe"

# 检查 Bot 是否在群组中
# 在群组发送: @your_bot /start
```

### Q3: Hook 未触发

**解决方案**:
```bash
# 检查配置
cat ~/.claude/settings.json | jq '.hooks'

# 检查文件权限
ls -la ~/.claude/hooks/notify-agi.sh

# 查看日志
tail -f /home/ubuntu/clawd/data/claude-code-results/hook.log
```

### Q4: 路径错误

**解决方案**:
```bash
# 查找实际路径
which claude
which openclaw

# 更新脚本路径
# 编辑 ~/.claude/scripts/dispatch-claude-code.sh
# 修改 RUNNER="/correct/path/to/claude_code_run.py"
```

---

## 📚 更多文档

- **完整文档**: `README.md`
- **维护建议**: `MAINTENANCE.md`
- **故障排查**: `TROUBLESHOOTING.md`
- **配置说明**: `CONFIG.md`

---

## 🆘 获取帮助

遇到问题？

1. 查看 `TROUBLESHOOTING.md`
2. 检查 `hook.log` 日志文件
3. 运行 `claude --version` 确认版本
4. 检查网络连接: `curl -I https://api.anthropic.com`

---

**部署完成后，你将拥有**:
- ✅ 自动任务派发系统
- ✅ 任务完成自动通知
- ✅ JSON 结果文件自动生成
- ✅ 与 OpenClaw AGI 无缝集成

🎉 享受自动化带来的便利！
