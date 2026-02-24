#!/bin/bash
set -e

echo "=== Claude Code Hooks 安装脚本 ==="
echo ""

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查依赖
echo "1. 检查依赖..."
MISSING=0

for cmd in claude python3 jq curl; do
    if ! which $cmd > /dev/null 2>&1; then
        echo -e "${RED}✗ $cmd 未安装${NC}"
        MISSING=1
    else
        echo -e "${GREEN}✓ $cmd${NC}"
    fi
done

if [ $MISSING -eq 1 ]; then
    echo ""
    echo -e "${RED}错误: 缺少必需依赖${NC}"
    echo ""
    echo "请安装缺失的依赖:"
    echo "  Ubuntu/Debian: sudo apt install -y python3 jq curl npm"
    echo "  macOS: brew install python3 jq curl npm"
    echo "  Claude Code: npm install -g @anthropic-ai/claude-code"
    exit 1
fi

echo -e "${GREEN}✅ 依赖检查通过${NC}"
echo ""

# 创建目录
echo "2. 创建目录..."
mkdir -p ~/.claude/hooks
mkdir -p ~/.claude/scripts
echo -e "${GREEN}✅ 目录创建完成${NC}"
echo ""

# 复制文件
echo "3. 复制文件..."
if [ -f hooks/notify-agi.sh ]; then
    cp hooks/notify-agi.sh ~/.claude/hooks/
    chmod +x ~/.claude/hooks/notify-agi.sh
    echo -e "${GREEN}✓ notify-agi.sh${NC}"
else
    echo -e "${RED}✗ hooks/notify-agi.sh 不存在${NC}"
    exit 1
fi

if [ -f scripts/dispatch-claude-code.sh ]; then
    cp scripts/dispatch-claude-code.sh ~/.claude/scripts/
    chmod +x ~/.claude/scripts/dispatch-claude-code.sh
    echo -e "${GREEN}✓ dispatch-claude-code.sh${NC}"
else
    echo -e "${RED}✗ scripts/dispatch-claude-code.sh 不存在${NC}"
    exit 1
fi

if [ -f scripts/claude_code_run.py ]; then
    cp scripts/claude_code_run.py ~/.claude/scripts/
    chmod +x ~/.claude/scripts/claude_code_run.py
    echo -e "${GREEN}✓ claude_code_run.py${NC}"
else
    echo -e "${YELLOW}⚠ scripts/claude_code_run.py 不存在（可选）${NC}"
fi

echo -e "${GREEN}✅ 文件复制完成${NC}"
echo ""

# 配置 Claude Code
echo "4. 配置 Claude Code..."
if [ ! -f ~/.claude/settings.json ]; then
    if [ -f hooks/claude-settings.json ]; then
        cp hooks/claude-settings.json ~/.claude/settings.json
        echo -e "${GREEN}✓ settings.json 已创建${NC}"
    else
        echo -e "${YELLOW}⚠ hooks/claude-settings.json 不存在，跳过${NC}"
    fi
else
    echo -e "${YELLOW}⚠ settings.json 已存在，跳过${NC}"
fi

# 检查 Claude Code 配置
if [ ! -f ~/.claude/config.json ]; then
    echo ""
    echo -e "${YELLOW}⚠ Claude Code 配置文件不存在 (~/.claude/config.json)${NC}"
    echo "请创建配置文件并设置 API Key:"
    echo ""
    echo "cat > ~/.claude/config.json << EOF"
    echo "{"
    echo "  \"apiKey\": \"sk-ant-api03-...\","
    echo "  \"apiUrl\": \"https://api.anthropic.com/v1\""
    echo "}"
    echo "EOF"
else
    echo -e "${GREEN}✓ Claude Code 配置文件已存在${NC}"
fi

echo ""
echo "=== 安装完成 ==="
echo ""

# 提示配置环境变量
echo -e "${YELLOW}请设置以下环境变量:${NC}"
echo ""
echo "  export ANTHROPIC_API_KEY=\"sk-ant-api03-...\""
echo "  export TELEGRAM_BOT_TOKEN=\"123456789:ABC...\""
echo ""

# 提示测试
echo -e "${YELLOW}然后运行测试:${NC}"
echo ""
echo "  ~/.claude/scripts/dispatch-claude-code.sh \\"
echo "    -p \"say hello\" \\"
echo "    -n \"test\" \\"
echo "    -g \"-1003595599679\""
echo ""

# 提示文档
echo "📚 查看文档:"
echo "  - README.md: 项目说明"
echo "  - DEPLOYMENT.md: 部署指南"
echo "  - CONFIG.md: 配置说明"
echo "  - TROUBLESHOOTING.md: 故障排查"
echo ""

# 创建结果目录
mkdir -p /home/ubuntu/clawd/data/claude-code-results
echo -e "${GREEN}✅ 结果目录已创建: /home/ubuntu/clawd/data/claude-code-results${NC}"
