<div align="center">

# email-cli

### 给**多账号**的邮箱管家

**你有多少个邮箱？散在几个地方？——这个工具一条命令扫完所有账号：列信、搜信、读正文、提验证码、统计、标记已读。**

[![License: MIT](https://img.shields.io/badge/License-MIT-black)](./LICENSE)
[![Python](https://img.shields.io/badge/python-3.9%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![macOS](https://img.shields.io/badge/macOS-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Zero dependencies](https://img.shields.io/badge/dependencies-0-success)](#依赖)

`邮箱` · `多账号` · `Gmail` · `收件箱` · `验证码` · `邮件管理` · `mailctl` · `Apple Mail` · `Chrome`

</div>

## 为什么需要它

同一台 Mac 上，多个邮箱分散在不同地方，跨应用查信没有入口：

| 账号类型 | 在哪 | 跨应用查信的问题 |
|---|---|---|
| Apple Mail 已配置 | 系统邮箱（IMAP） | 只能用 Mail.app 看，没有统一入口 |
| 只在 Chrome 登录 | Gmail 网页 | Mail.app 里根本没有这个号 |

以前想知道「哪个邮箱最近收了什么」「验证码在哪封信里」，得自己一个个切过去。
`mailctl` 把这层收掉：**省略 `--account` 就是扫全部账号**。

## 安装

```bash
git clone git@github.com:webkubor/email-cli.git ~/dev/devtools/email-cli
cd ~/dev/devtools/email-cli && ./install.sh
```

装两样：`~/.local/bin/mailctl`（CLI 本体，软链）+ `~/.local/bin/mailtui`（终端界面，软链）+
各 Agent 的 skills 目录（skill 文档，软链）。

```bash
mailctl accounts          # 看看装好了没有
mailtui                   # 打开终端界面
```

## 终端界面

不想记命令就直接跑 `mailtui`：

```
 mailctl · 邮箱管家                                4 个账号 · 3 Gmail
●webkub@gmail ○webkub@163 ○panchu@gmail ○museav@gmail [Apple Mail]
─────────────────────────────────────────────────────────────────
 邮件(12)    正文
▶ ● In Vegas December 1-3? Join Cloudflare's Region: Earth
    Cloudflare <em@em1.c>   Sat Nov 28 2026
  ● mailcase-deletion_scheduled-89143559 | Project scheduled
    GitLab <notifications@git>   Sat Nov 28 2026
  · 1 new project available to import
    Vercel <notifications@vercel>   Sat Nov 28 2026
─────────────────────────────────────────────────────────────────
 ↑↓/jk 选择  Enter 正文  / 搜索  a 切账号  m 标记已读  r 刷新  q 退出
```

| 键 | 做什么 |
|---|---|
| `↑` `↓` / `j` `k` | 选邮件 |
| `Enter` | 打开正文 |
| `/` | 搜索（回车执行，Esc 取消） |
| `a` / `1`-`9` | 切换账号 |
| `m` | 标记已读 |
| `r` | 刷新 |
| `q` | 退出 |

**TUI 和 CLI 是同一套数据**：界面调用的是 CLI 的 `fetch_messages` / `mark_read`，
所以「界面上看到的」和「命令输出的」永远是同一份。Agent 用 `mailctl ... --json`
拿到的也是这份数据。

非交互体检：`mailtui --dump` 把界面渲染成纯文本（不开终端也能看布局），
带颜色 —— 跟真终端长得一样，调试时看到的就是实际效果。

### 颜色

CLI 与 TUI **共用同一套颜色定义**（在 `mailctl` 的 `COLOR` 表里），不会出现两处各写一套：

| 颜色 | 含义 |
|---|---|
| 品红 | 标题、账号名 |
| 青色 | 通道名、正文元信息 |
| 黄色 | 未读 |
| 灰色 | 次要信息（日期、计数、快捷键提示） |
| 绿色 | Gmail 账号 |

颜色**只在终端里上色**：管道输出、`NO_COLOR` 环境变量、非 TTY 一律输出纯文本 ——
Agent 读到的必须是干净文本。强制上色用 `MAILCTL_FORCE_COLOR=1`。

## 用法

```bash
mailctl accounts                    # 我有哪些邮箱、每个能做什么
mailctl list --limit 3              # 所有账号最近收了什么
mailctl search --query GitLab       # 所有账号里搜
mailctl codes --query 验证码        # 所有账号里找验证码（关键词优先定位，不按数字长度瞎猜）
mailctl read --account <邮箱> --id 0  # 读某封正文
mailctl stats                       # 各账号收件箱统计
mailctl mark --account <邮箱> --id 0 --read   # 标记已读/未读
mailctl list --json                 # 机器可读输出（TUI / Agent 用同一份数据）
mailctl send --from <A> --to <T> --subject <S> --body <B> --yes   # 发信（走 SMTP）
```

`--account` **可省略**：省略即遍历所有可读账号，每个账号前打印 `## <账号>（通道）` 分隔，
单个账号失败不打断其他账号。可写邮箱全名、邮箱前缀（`kubor`、`vex`）或 Apple Mail 账户名（`谷歌`）。

## 两条读信通道

| 通道 | 覆盖账号 | 列信 | 搜信 | 读正文 | 验证码 | 统计 | 标记已读 |
|---|---|---|---|---|---|---|---|
| `mail` | Apple Mail 已配置的账号 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `web` | 只在浏览器登录的账号 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

`mailctl accounts` 会标出每个账号走的哪条通道。

web 通道走的是**浏览器当前会话**，所以每次读信前会先核对浏览器里实际登录的是哪个邮箱，
和请求的账号不一致就直接报错、不返回任何信（静默读到别人的信箱比报错更坏）。

## 接入新账号

本工具不负责新建邮箱（账号设置必须在网页里点）。新账号接入后：

- **要在 mailctl 里能读**：在 Apple Mail「账户」里加这个邮箱（IMAP）。
- **只在 Chrome 登录也行**：走 web 通道，列信/搜信/读正文/提验证码/统计/标记已读都支持。
- 两种方式都不生效时，mailctl 会明确报「找不到账号」，不假装支持。

## 依赖

- Python 3.9+（**只用标准库**，无第三方依赖）
- macOS（读 Apple Mail 用 `osascript`；web 通道需 `ego-browser`）

## 硬约束（实测，别绕过）

- **读属性逐封懒加载**，约 2–3 秒一封，`--limit` 别开太大。
- `whose` 过滤走服务端索引（毫秒级）——「先筛后读」比全量扫快两个数量级。
- Gmail 是 SPA，**只 goto 搜索 URL 不重新渲染**，必须 reload 一次才拿到搜索结果。
- **不做**：星标、移动、删除、改账号设置（Gmail 的 flagged 属性写入实测报类型转换错误）。
- 发送前设置 `MAILCTL_SMTP_HOST`（隐式 TLS，默认 465，可用 `MAILCTL_SMTP_PORT` 修改）。服务器要求认证时，设置 `MAILCTL_SMTP_USER` 和 `MAILCTL_SMTP_PASSWORD`。省略 `--yes` 只预览，不连接服务器。也可将 `MAILCTL_SEND_BACKEND` 设为一个可执行文件以替代 SMTP；它接收 `--from/--to/--subject/--html-file` 和可选 `--cc`，退出码透传。

## 给 Agent 用

`SKILL.md` 是本工具的 Agent 侧说明（触发词、命令表、约束），`install.sh` 会把它软链进
Claude Code / Codex / agents / DSH / magpie / hermes / gemini / antigravity 的 skills 目录。
之后直接用自然语言问即可，例如「邮箱里有验证码吗」「帮我看下有没有 GitHub 的通知」。

## 开发

```bash
python3 -I -m unittest discover -s tests -v
```

## 相关文档

- [本机 GitHub 开源项目盘点](docs/repo-inventory.md) — 33 个 GitHub 仓库全景，
  含与 `lite-browser` 的功能重叠分析与 `dotfiles` 定位说明

## License

MIT
