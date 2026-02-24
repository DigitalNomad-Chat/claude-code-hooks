# 故障排查

本文档提供常见问题的解决方案。

---

## 📋 目录

- [Claude Code 问题](#claude-code-问题)
- [Telegram 问题](#telegram-问题)
- [Hook 问题](#hook-问题)
- [路径问题](#路径问题)
- [网络问题](#网络问题)

---

## Claude Code 问题

### 问题: "Not logged in · Please run /login"

**症状**:
```
Not logged in · Please run /login
```

**原因**: API Key 未配置或无效

**解决方案**:

1. **检查配置文件**:
```bash
cat ~/.claude/config.json
```

2. **设置 API Key**:
```bash
# 方法 1: 配置文件
cat > ~/.claude/config.json << 'EOF'
{
  "apiKey": "sk-ant-api03-..."
}
EOF

# 方法 2: 环境变量
export ANTHROPIC_API_KEY="sk-ant-api03-..."
```

3. **验证**:
```bash
claude -p "say hello"
```

---

### 问题: "Claude Code cannot be launched inside another Claude Code session"

**症状**:
```
Error: Claude Code cannot be launched inside another Claude Code session.
```

**原因**: 嵌套会话冲突

**解决方案**:

1. **退出当前会话**，然后在终端中运行
2. **或使用 nohup**:
```bash
nohup ~/.claude/scripts/dispatch-claude-code.sh \
  -p "任务描述" \
  -n "task-name" \
  -g "group-id" &
```

---

### 问题: Claude Code 执行缓慢

**可能原因**:
- 网络延迟
- API 限流
- 模型加载时间

**解决方案**:

1. **检查网络**:
```bash
ping api.anthropic.com
curl -I https://api.anthropic.com
```

2. **使用更快的模型**:
```bash
export ANTHROPIC_MODEL="claude-3-5-haiku-20241022"
```

3. **增加超时时间**:
```bash
~/.claude/scripts/dispatch-claude-code.sh \
  --timeout 300 \
  -p "任务描述"
```

---

## Telegram 问题

### 问题: "Network request for 'sendMessage' failed!"

**症状**:
```
[telegram] message failed: Network request for 'sendMessage' failed!
```

**原因**: 网络连接问题或 Bot 配置错误

**解决方案**:

1. **测试网络连接**:
```bash
curl -I https://api.telegram.org
```

2. **验证 Bot Token**:
```bash
curl "https://api.telegram.org/bot<your-token>/getMe"
```

3. **检查 Bot 是否在群组中**:
   - 在群组中发送: `@your_bot /start`
   - 检查 Bot 是否有发送权限

4. **测试直接 API 调用**:
```bash
curl -X POST "https://api.telegram.org/bot<token>/sendMessage" \
  -d "chat_id=<group-id>" \
  -d "text=测试消息"
```

---

### 问题: Bot 无响应

**症状**: 发送命令后 Bot 没有反应

**可能原因**:
- Bot 未运行
- Token 错误
- 网络问题

**解决方案**:

1. **检查 Bot 状态**:
```bash
curl "https://api.telegram.org/bot<token>/getMe"
```

2. **检查 Webhook** (如果有):
```bash
curl "https://api.telegram.org/bot<token>/getWebhookInfo"
```

3. **删除 Webhook** (改用轮询):
```bash
curl "https://api.telegram.org/bot<token>/deleteWebhook"
```

---

### 问题: 群组中收不到消息

**症状**: 任务完成但群组没有通知

**可能原因**:
- Bot 不在群组中
- 群组 ID 错误
- Bot 权限不足

**解决方案**:

1. **验证群组 ID**:
```bash
# 发送消息到群组，然后查看更新
curl "https://api.telegram.org/bot<token>/getUpdates" | jq '.'
```

2. **添加 Bot 到群组**:
   - 打开群组设置
   - 添加成员
   - 搜索 Bot 用户名
   - 添加并设为管理员（推荐）

3. **测试发送**:
```bash
curl -X POST "https://api.telegram.org/bot<token>/sendMessage" \
  -d "chat_id=<group-id>" \
  -d "text=测试消息"
```

---

## Hook 问题

### 问题: Hook 未触发

**症状**: 任务完成但 latest.json 未生成

**可能原因**:
- Hook 未注册
- 脚本无执行权限
- 配置错误

**解决方案**:

1. **检查 Hook 配置**:
```bash
cat ~/.claude/settings.json | jq '.hooks'
```

2. **检查文件权限**:
```bash
ls -la ~/.claude/hooks/notify-agi.sh
# 应该是 -rwxr-xr-x
```

3. **手动测试 Hook**:
```bash
echo '{"session_id":"test"}' | ~/.claude/hooks/notify-agi.sh
```

4. **查看日志**:
```bash
tail -f /home/ubuntu/clawd/data/claude-code-results/hook.log
```

---

### 问题: Hook 输出为空

**症状**: latest.json 生成但 output 字段为空

**可能原因**:
- Hook 触发太早（输出未写入）
- task-output.txt 路径错误
- 权限问题

**解决方案**:

1. **增加等待时间**:
编辑 `notify-agi.sh`:
```bash
# 将 sleep 1 改为 sleep 3
sleep 3
```

2. **检查输出文件**:
```bash
ls -la /home/ubuntu/clawd/data/claude-code-results/task-output.txt
cat /home/ubuntu/clawd/data/claude-code-results/task-output.txt
```

3. **检查工作目录**:
```bash
cat ~/.claude/settings.json | jq '.paths'
```

---

## 路径问题

### 问题: "python3: can't open file '...'"

**症状**:
```
python3: can't open file '/path/to/claude_code_run.py': No such file or directory
```

**原因**: 脚本路径配置错误

**解决方案**:

1. **查找实际路径**:
```bash
find /root -name "claude_code_run.py" 2>/dev/null
find /home -name "claude_code_run.py" 2>/dev/null
```

2. **更新脚本路径**:
编辑 `~/.claude/scripts/dispatch-claude-code.sh`:
```bash
# 修改 RUNNER 变量
RUNNER="/correct/path/to/claude_code_run.py"
```

3. **或使用符号链接**:
```bash
ln -s /actual/path/to/claude_code_run.py /expected/path/
```

---

### 问题: "which: no claude in ..."

**症状**:
```
which: no claude in ...
```

**原因**: Claude Code CLI 未安装或不在 PATH 中

**解决方案**:

1. **检查安装**:
```bash
npm list -g @anthropic-ai/claude-code
```

2. **重新安装**:
```bash
npm install -g @anthropic-ai/claude-code
```

3. **检查 PATH**:
```bash
echo $PATH
which npm
npm config get prefix
```

4. **添加到 PATH**:
```bash
export PATH="$PATH:$(npm config get prefix)/bin"
```

---

## 网络问题

### 问题: API 请求超时

**症状**: 长时间无响应后超时

**可能原因**:
- 防火墙阻止
- 代理配置错误
- DNS 解析问题

**解决方案**:

1. **测试连接**:
```bash
curl -I https://api.anthropic.com
curl -I https://api.telegram.org
```

2. **检查防火墙**:
```bash
sudo ufw status
sudo iptables -L
```

3. **配置代理** (如果需要):
```bash
export HTTP_PROXY="http://proxy.example.com:8080"
export HTTPS_PROXY="http://proxy.example.com:8080"
```

4. **检查 DNS**:
```bash
nslookup api.anthropic.com
nslookup api.telegram.org
```

---

### 问题: 使用自定义代理时连接失败

**症状**: 使用 `http://127.0.0.1:3456` 时失败

**可能原因**:
- 代理服务未运行
- 端口错误
- API Key 错误

**解决方案**:

1. **检查代理服务**:
```bash
netstat -tunlp | grep 3456
ps aux | grep 3456
```

2. **测试代理**:
```bash
curl -H "x-api-key: <key>" http://127.0.0.1:3456/v1/messages \
  -d '{"model":"claude-3","max_tokens":10,"messages":[{"role":"user","content":"hi"}]}'
```

3. **检查配置**:
```bash
cat ~/.claude/config.json
env | grep ANTHROPIC
```

---

## 诊断命令

### 完整诊断

```bash
#!/bin/bash

echo "=== Claude Code Hooks 诊断 ==="
echo ""

echo "1. Claude Code CLI:"
which claude
claude --version
echo ""

echo "2. 配置文件:"
echo "   ~/.claude/config.json:"
cat ~/.claude/config.json 2>/dev/null || echo "   不存在"
echo ""
echo "   ~/.claude/settings.json (hooks):"
cat ~/.claude/settings.json | jq '.hooks' 2>/dev/null || echo "   不存在或无效"
echo ""

echo "3. 脚本文件:"
ls -la ~/.claude/hooks/notify-agi.sh
ls -la ~/.claude/scripts/dispatch-claude-code.sh
echo ""

echo "4. 环境变量:"
echo "   ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:+已设置}"
echo "   TELEGRAM_BOT_TOKEN: ${TELEGRAM_BOT_TOKEN:+已设置}"
echo ""

echo "5. 网络连接:"
curl -I -s https://api.anthropic.com | head -1
curl -I -s https://api.telegram.org | head -1
echo ""

echo "6. 结果目录:"
ls -la /home/ubuntu/clawd/data/claude-code-results/ 2>/dev/null || echo "   目录不存在"
echo ""

echo "7. Hook 日志 (最后5行):"
tail -5 /home/ubuntu/clawd/data/claude-code-results/hook.log 2>/dev/null || echo "   日志不存在"
```

保存为 `diagnose.sh` 并运行:
```bash
bash diagnose.sh
```

---

## 获取帮助

如果以上方案都无法解决问题：

1. **收集日志**:
```bash
# Hook 日志
cat /home/ubuntu/clawd/data/claude-code-results/hook.log

# 系统日志
journalctl -u openclaw-gateway -n 50
```

2. **检查版本**:
```bash
claude --version
openclaw --version
python3 --version
```

3. **查看文档**:
- [README.md](README.md)
- [CONFIG.md](CONFIG.md)
- [DEPLOYMENT.md](DEPLOYMENT.md)

---

**最后更新**: 2026-02-24
