#!/usr/bin/env bash
# 把 mailctl 的 SKILL.md 挂进本机各 Agent 的 skills 目录。
#
# 为什么单独一个安装器：mailctl 本体已经由 dotfiles 的 install.sh 装到
# ~/.local/bin/mailctl（软链到仓库），这里只负责让 Agent 能「看见」这个能力。
#
# 用法：
#   ./install-skill.sh --list     看会装到哪些目录
#   ./install-skill.sh            安装（默认软链）
#   ./install-skill.sh --uninstall 卸载
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$HERE/SKILL.md"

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

if [ ! -f "$SOURCE" ]; then
  echo "找不到 $SOURCE" >&2
  exit 1
fi

installed=0; skipped=0
for entry in "${FRAMEWORKS[@]}"; do
  name="${entry%%:*}"
  rel="${entry#*:}"
  dir="$HOME/$rel"
  if [ ! -d "$dir" ]; then
    echo "跳过 ${name}（${dir} 不存在）"
    skipped=$((skipped+1))
    continue
  fi
  target="$dir/mailctl"

  if [ "$MODE" = "list" ]; then
    echo "$name -> $target"
    continue
  fi

  if [ "$MODE" = "uninstall" ]; then
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$SOURCE" ]; then
      rm "$target"; echo "已卸载 ${name}"
    fi
    continue
  fi

  # 已链到本仓库就跳过；链到别处的不静默覆盖，先说一声
  if [ -L "$target" ]; then
    current="$(readlink "$target")"
    if [ "$current" = "$SOURCE" ]; then
      echo "已安装 ${name}（跳过）"; skipped=$((skipped+1)); continue
    fi
    echo "⚠️  ${name} 的 mailctl 已指向别处（${current}），已替换"
  fi
  mkdir -p "$dir"
  ln -sfn "$SOURCE" "$target"
  echo "已安装 ${name} -> ${target}"
  installed=$((installed+1))
done

[ "$MODE" = "list" ] && exit 0
echo "完成：新装 ${installed}，跳过 ${skipped}"
