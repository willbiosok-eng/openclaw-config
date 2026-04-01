#!/bin/bash
# skills-global-setup.sh
# 一键安装并配置三个全局技能：ontology、self-improving、agent-browser
# 适用于每个 bot 的环境

set -e

echo "=== 全局技能一键配置脚本 ==="
echo ""

# 1. 安装 clawhub（如果没有）
if ! command -v clawhub &>/dev/null; then
    echo "[1/5] 安装 clawhub CLI..."
    npm install -g clawhub
else
    echo "[1/5] clawhub 已安装，跳过"
fi

# 2. 安装三个技能到全局目录 ~/.openclaw/skills/
echo ""
echo "[2/5] 安装三个技能到 ~/.openclaw/skills/..."
mkdir -p ~/.openclaw/skills

clawhub install oswalpalash/ontology --workdir ~/.openclaw 2>/dev/null && echo "  ✓ ontology" || echo "  ⚠ ontology"
clawhub install ivangdavila/self-improving --workdir ~/.openclaw 2>/dev/null && echo "  ✓ self-improving" || echo "  ⚠ self-improving"
clawhub install matrixy/agent-browser-clawdbot --workdir ~/.openclaw 2>/dev/null && echo "  ✓ agent-browser" || echo "  ⚠ agent-browser"

# 3. 安装 agent-browser 命令行工具
echo ""
echo "[3/5] 安装 agent-browser 命令..."
if ! command -v agent-browser &>/dev/null; then
    npm install -g agent-browser && agent-browser install
    echo "  ✓ agent-browser CLI + Chrome"
else
    echo "  agent-browser 已安装，跳过"
fi

# 4. 初始化 self-improving 目录结构
echo ""
echo "[4/5] 初始化 self-improving 目录结构..."
mkdir -p ~/self-improving/{projects,domains,archive}

init_file() {
    local f="$1"
    local content="$2"
    if [ ! -f "$f" ] || [ $(wc -c < "$f" 2>/dev/null || echo 0) -lt 10 ]; then
        echo "$content" > "$f"
    fi
}

init_file ~/self-improving/memory.md '# Self-Improving Memory

## Confirmed Preferences
## Active Patterns
## Recent (last 7 days)
'

init_file ~/self-improving/index.md '# Memory Index

## HOT
- memory.md: 0 lines

## WARM
- (no namespaces yet)

## COLD
- (no archives yet)

Last compaction: never
'

init_file ~/self-improving/corrections.md '# Corrections Log

<!-- Format:
## YYYY-MM-DD
- [HH:MM] Changed X → Y
  Type: format|technical|communication|project
  Context: where correction happened
  Confirmed: pending | yes | no
-->
'

init_file ~/self-improving/heartbeat-state.md '# Self-Improving Heartbeat State

last_heartbeat_started_at: never
last_reviewed_change_at: never
last_heartbeat_result: never

## Last actions
- none yet
'

echo "  ✓ self-improving 目录和文件初始化完成"

# 5. 验证安装结果
echo ""
echo "[5/5] 验证安装结果..."
echo "  技能目录：$(ls ~/.openclaw/skills/ 2>/dev/null | wc -l | tr -d ' ') 个技能"
echo "  self-improving：$(ls ~/self-improving/ 2>/dev/null | wc -l | tr -d ' ') 个文件"
echo "  agent-browser：$(agent-browser --version 2>/dev/null || echo '已安装')"

echo ""
echo "=== 安装完成 ==="
echo ""
echo "如需更新技能，运行：~/.openclaw/scripts/skills-global-setup.sh"
