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

echo "[1/2] skills（四个工具共用同一份内容）"
link_dir "$KIT/skills" "$HOME/.agents/skills"      # OpenCode + ZCode 兼容路径
link_dir "$KIT/skills" "$HOME/.claude/skills"      # Claude Code
link_dir "$KIT/skills" "$HOME/.workbuddy/skills"   # WorkBuddy

echo "[2/2] OpenCode 全局配置（skills 数组 + instructions + MCP）"
link_dir "$KIT/config/opencode.jsonc" "$HOME/.config/opencode/opencode.jsonc"

echo
echo "注意:"
echo "  - ZCode 通过 ~/.agents/skills 已覆盖，不要再链 ~/.zcode/skills（避免同 ID 双重注册）"
echo "  - deepseekharness: 确认其 skill 发现路径后，在上方追加一行 link_dir"
echo "  - config/opencode.jsonc 里 debug-port 的绝对路径是本机专用，换机器需调整"

echo
echo "校验:"
fail=0
for d in "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.workbuddy/skills"; do
  if [ -e "$d/tdd/SKILL.md" ]; then echo "  OK   $d"; else echo "  FAIL $d"; fail=1; fi
done
[ -e "$HOME/.config/opencode/opencode.jsonc" ] && echo "  OK   ~/.config/opencode/opencode.jsonc" || { echo "  FAIL opencode.jsonc"; fail=1; }
exit "$fail"
