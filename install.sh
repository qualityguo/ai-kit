#!/usr/bin/env bash
# ai-kit 安装脚本：把 skills 与 MCP 配置分发到各 agent 工具（幂等，可重复执行）
# 用法: ./install.sh
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

link_dir() {
  # link_dir <仓库内源> <目标链接位置>；目标若是真实目录则先备份
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    ln -sfn "$src" "$dst"
  elif [ -e "$dst" ]; then
    local bak="${dst}.bak-${STAMP}"
    echo "  备份已有目录: $dst -> $bak"
    mv "$dst" "$bak"
    ln -sfn "$src" "$dst"
  else
    ln -sfn "$src" "$dst"
  fi
  echo "  $dst -> $src"
}

echo "[1/4] skills（四个工具共用同一份内容）"
link_dir "$KIT/skills" "$HOME/.agents/skills"      # OpenCode + ZCode 兼容路径
link_dir "$KIT/skills" "$HOME/.claude/skills"      # Claude Code
link_dir "$KIT/skills" "$HOME/.workbuddy/skills"   # WorkBuddy

echo "[2/4] OpenCode 全局配置（skills 数组 + instructions + MCP）"
link_dir "$KIT/config/opencode.jsonc" "$HOME/.config/opencode/opencode.jsonc"

echo "[3/4] WorkBuddy 配置（MCP + debug-port 全局规则）"
# WorkBuddy 的 mcp.json 用 mcpServers.{command,args} 格式，与 OpenCode 的 mcp.servers 不同
link_dir "$KIT/config/workbuddy-mcp.json" "$HOME/.workbuddy/mcp.json"
# WorkBuddy Code 的用户级规则：启动时加载 ~/.codebuddy/rules/*.md。
# debug-port.md 带 frontmatter（alwaysApply: true），原文即规则文件，不再复制一份。
link_dir "$KIT/docs/debug-port.md" "$HOME/.codebuddy/rules/debug-port.md"

echo "[4/4] debug-port 二进制（~/.local/bin，PATH 内）"
DEBUG_PORT_DIR="${DEBUG_PORT_DIR:-$HOME/debug-port}"
if [ -f "$HOME/.local/bin/debug-port" ] && [ ! -L "$HOME/.local/bin/debug-port" ]; then
  echo "  已有真实安装: $HOME/.local/bin/debug-port（由 debug-port 仓库的 just artifact 维护，跳过）"
elif [ -x "$DEBUG_PORT_DIR/bin/debug-port" ]; then
  echo "  无真实安装，回退为 symlink -> checkout 产物"
  link_dir "$DEBUG_PORT_DIR/bin/debug-port" "$HOME/.local/bin/debug-port"
else
  echo "  跳过: 无已安装二进制，也无 $DEBUG_PORT_DIR checkout"
  echo "  安装方式（二选一）:"
  echo "    a) debug-port 仓库里跑 just artifact"
  echo "    b) 免 clone 直装: curl -fsSL https://raw.githubusercontent.com/qualityguo/debug-port/main/scripts/install.sh | bash"
fi

echo
echo "注意:"
echo "  - ZCode 通过 ~/.agents/skills 已覆盖，不要再链 ~/.zcode/skills（避免同 ID 双重注册）"
echo "  - deepseekharness: 确认其 skill 发现路径后，在上方追加一行 link_dir"
echo "  - 换机器: clone 本仓库到 ~/ai-kit（config 里写死了 ~/ai-kit 与 ~/.local/bin），debug-port 的 checkout 位置用 DEBUG_PORT_DIR 环境变量指定"
echo "  - WorkBuddy: 首次链上 mcp.json 后需在「插件/MCP 服务器 → 我的 MCP」点一次「信任」；规则与 mcp.json 改动新建对话生效"

echo
echo "校验:"
fail=0
for d in "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.workbuddy/skills"; do
  if [ -e "$d/tdd/SKILL.md" ]; then echo "  OK   $d"; else echo "  FAIL $d"; fail=1; fi
done
[ -e "$HOME/.config/opencode/opencode.jsonc" ] && echo "  OK   ~/.config/opencode/opencode.jsonc" || { echo "  FAIL opencode.jsonc"; fail=1; }
[ -e "$HOME/.workbuddy/mcp.json" ] && echo "  OK   ~/.workbuddy/mcp.json" || { echo "  FAIL workbuddy mcp.json"; fail=1; }
[ -e "$HOME/.codebuddy/rules/debug-port.md" ] && echo "  OK   ~/.codebuddy/rules/debug-port.md" || { echo "  FAIL workbuddy rule"; fail=1; }
exit "$fail"
