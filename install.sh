#!/usr/bin/env bash
# email-cli 安装器：把 CLI 和 skill 装到本机。
#
# 装两样东西：
#   1. CLI 本体 → ~/.local/bin/mailctl（软链到本仓，改了这边那边立刻生效）
#      外加终端界面 → ~/.local/bin/mailtui（同一个仓，同一份数据层）
#   2. skill 目录 → 各 Agent 的 skills 目录（软链），让 Agent 能「看见」这个能力
#
# 为什么 skill 挂的是**目录**而不是 SKILL.md 单文件：各 Agent 的 skill 发现逻辑
# 都按「skills/<name>/SKILL.md」找目录，链单个文件的话 Agent 根本扫不到
# （2026-11-28 实测：链成文件后 cs skill list / 各 Agent 都看不见这个能力）。
#
# 用法：
#   ./install.sh              安装 CLI + skill
#   ./install.sh --list       看会装到哪些位置
#   ./install.sh --uninstall  卸载
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$HERE"
CLI_SOURCE="$HERE/scripts/mailctl"
TUI_SOURCE="$HERE/scripts/mailtui"
SKILL_SOURCE="$REPO"

# 各 Agent 的 skills 目录（相对 $HOME）。缺失的目录会被跳过而不是创建 ——
# 没装过的 Agent 不该凭空多出一个空目录。
FRAMEWORKS=(
  "claude:.claude/skills"
  "codex:.codex/skills"
  "agents:.agents/skills"
  "dsh:.dsh/skills"
  "magpie:.config/magpie/library/skills"
  "hermes:.hermes/skills"
  "gemini:.gemini/config/skills"
  "antigravity:.gemini/antigravity-cli/skills"
)

MODE="install"
case "${1:-}" in
  --list) MODE="list" ;;
  --uninstall) MODE="uninstall" ;;
  "") ;;
  *) echo "用法: $0 [--list|--uninstall]" >&2; exit 1 ;;
esac

if [ ! -f "$CLI_SOURCE" ]; then
  echo "找不到 $CLI_SOURCE" >&2
  exit 1
fi
if [ ! -f "$TUI_SOURCE" ]; then
  echo "找不到 $TUI_SOURCE" >&2
  exit 1
fi

BIN_DIR="$HOME/.local/bin"

install_cli() {
  mkdir -p "$BIN_DIR"
  for pair in "mailctl:$CLI_SOURCE" "mailtui:$TUI_SOURCE"; do
    local name="${pair%%:*}" source="${pair#*:}"
    local target="$BIN_DIR/$name"
    if [ "$MODE" = "uninstall" ]; then
      if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
        rm "$target"; echo "已卸载 $name -> $target"
      fi
      continue
    fi
    if [ "$MODE" = "list" ]; then
      echo "$name -> $target"; continue
    fi
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
      echo "$name 已安装（跳过）"; continue
    fi
    ln -sfn "$source" "$target"
    echo "已安装 $name -> $target"
  done
}

install_skill() {
  local installed=0 skipped=0
  for entry in "${FRAMEWORKS[@]}"; do
    name="${entry%%:*}"
    rel="${entry#*:}"
    dir="$HOME/$rel"
    if [ ! -d "$dir" ]; then
      echo "跳过 ${name}（${dir} 不存在）"
      skipped=$((skipped+1))
      continue
    fi
    # skill 目录里必须有 SKILL.md，Agent 靠它发现这个能力
    local target="$dir/mailctl"
    if [ "$MODE" = "list" ]; then
      echo "${name} -> ${target}"
      continue
    fi
    if [ "$MODE" = "uninstall" ]; then
      if [ -L "$target" ] && [ "$(readlink "$target")" = "$SKILL_SOURCE" ]; then
        rm "$target"; echo "已卸载 ${name}"
      fi
      continue
    fi
    # 已链到本仓就跳过；链到别处的不静默覆盖，先说一声
    if [ -L "$target" ]; then
      current="$(readlink "$target")"
      if [ "$current" = "$SKILL_SOURCE" ]; then
        echo "已安装 ${name}（跳过）"; skipped=$((skipped+1)); continue
      fi
      echo "⚠️  ${name} 的 mailctl 已指向别处（${current}），已替换"
    fi
    mkdir -p "$dir"
    ln -sfn "$SKILL_SOURCE" "$target"
    echo "已安装 ${name} -> ${target}"
    installed=$((installed+1))
  done
  if [ "$MODE" != "list" ]; then
    echo "skill 完成：新装 ${installed}，跳过 ${skipped}"
  fi
}

install_cli
install_skill
