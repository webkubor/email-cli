# Changelog

All notable changes to email-cli.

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
