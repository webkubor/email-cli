# Changelog

All notable changes to email-cli.

## [0.2.0] - 2026-11-28

- **新增终端界面 `mailtui`**（`scripts/mailtui`）：账号标签栏 + 邮件列表 + 正文双栏。
  - 与 CLI **共用同一套数据层**（`fetch_messages` / `fetch_body` / `mark_read`），
    人看的和 Agent 拿的是同一份数据；`mailctl list/search --json` 输出同一份。
  - 快捷键：`↑↓`/`jk` 选择、`Enter` 读正文、`/` 搜索、`a`/`1-9` 切账号、
    `m` 标记已读、`r` 刷新、`q` 退出。
  - `mailtui --dump` 非交互渲染成纯文本，用来验证布局和做脚本化体检。
  - 纯标准库 curses，零依赖。
- **CLI 加 `--json`**：`list` / `search` 输出机器可读格式。
- **抽出共用数据层** `fetch_messages` / `fetch_body` / `mark_read`，
  CLI 与 TUI 走同一份实现。
- 安装器同时装 `~/.local/bin/mailtui`。

## [0.1.0] - 2026-11-28

- **首次发布**：从 dotfiles 仓独立成仓（`gitlab.com/webkubor/dotfiles` → `email-cli`）。
  - `mailctl` CLI：清点账号、列信、搜信、读正文、提取验证码、标记已读、统计。
  - 两条读信通道：Apple Mail（`osascript`）与 Chrome 已登录账号（`ego-browser` + Gmail 网页）。
  - `--account` 可省略：省略即一次扫全部可读账号，单账号失败不打断其他账号。
  - web 通道读信前核对浏览器登录身份，避免读到别人的信箱。
  - 放宽 ego-browser 导航超时（15s → 60s），修复 Gmail 首屏超时导致 web 通道搜信/读信不可用。
  - **web 通道支持标记已读/未读**：勾选行 → 点工具栏「标记为已读 / 标记为未读」，
    判据用侧栏未读数。至此两条通道能力完全对齐。
  - `SKILL.md` 供 Agent 使用，`install.sh` 幂等安装 CLI 与 skill。
