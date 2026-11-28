# 本机 GitHub 开源项目盘点（2026-11-28）

盘点对象：`github.com/webkubor` 名下全部仓库 + 本机检出的所有仓（CS 台账 112 个）。
目的：找出**功能重叠**（同一个问题有两套实现）和**定位不清**（看不出干嘛用的）两类问题。

## 结论速览

- GitHub 名下 **33 个仓库**（30 public + 3 private），其中 2 个是 fork（`dsh-purge`、`nativecrew`）。
- 本机检出 **84 个仓**（GitHub 30 + GitLab 54）。
- **发现 1 处真实功能重叠**：`email-cli` ↔ `lite-browser` 的 `packages/mailcase`。
- **发现 1 处定位不清**：`dotfiles`（用户明确提出「不知道干啥的」）。

## 冲突项：邮箱/验证码能力有两个实现

| 维度 | `email-cli` | `lite-browser` → `packages/mailcase` |
|---|---|---|
| 定位 | 本机**多账号**邮箱统一入口（列信/搜信/读正文/提验证码/标记已读） | 自托管 Agent 浏览器 + **本地收件箱**（Mailpit）+ 单账号 IMAP 取码 |
| 运行方式 | 纯 CLI/TUI，Python 标准库零依赖 | Rust 主服务 + Docker Compose + Bun/Node |
| 覆盖范围 | 本机所有已登录邮箱（Apple Mail + Chrome） | 单个 IMAP 账号（icloud/gmail/outlook/163） |
| 取验证码 | 读网页/系统邮箱正文，字面提取 4–8 位数字 | IMAP 直连，服务端 `waitForCode`，关键词+语义定位 |
| 凭据 | **零凭据**（用系统已登录态） | 应用专用密码 / XOAUTH2 token（走 kyvault 注入） |
| 依赖 | 无（ego-browser 除外） | Docker、Rust、Bun、Mailpit、Camoufox 1.3GB |

### 为什么这不算「重复造轮子」

两者解决的是**不同层的问题**：

- `mailcase` 是**服务端持续监听**（`watch` 子命令等新验证码），适合自动化流程里等一次性密码；
  但它要求你**额外申请应用专用密码**，且 Gmail/163 直连在本机被 FlClash fake-ip 劫持（实测握手 EOF）。
- `email-cli` 是**零凭据读已登录邮箱**，本机 4 个账号立刻可用；它是「人在终端里看信」的工具。

**分工**：日常看信、查验证码 → `email-cli`；需要常驻服务、等新码、与 MCP/Agent 编排 → `mailcase`。
**唯一重叠点**是「从邮件里提取验证码」这段逻辑，两边各写了一份（口径还不一样：
`email-cli` 只做字面提取，`mailcase` 带关键词定位与三态语义）。

### 建议（未执行，等 owner 拍板）

保持两仓独立，但把**验证码提取口径**统一到一处，避免同一件事两种判定。
`mailcase/src/extract.ts` 的关键词表更完备，`email-cli` 的字面口径更保守。

## 定位不清项：`dotfiles`

用户原话：「这个仓都不知道干啥的，还要拆出去一个独立仓」。

**它是什么**：本机**基础设施配置**的总仓 —— shell 配置、工具链 PATH 真源、自写 LaunchAgents、快照脚本。
`home/` 下按 `$HOME` 相对路径 1:1 镜像，用软链安装。

**为什么必须独立于工具仓**：工具（如 `email-cli`）有名字、有版本、能单独发布和被引用；
配置没有版本语义，也没有发布流程。两者混在一起，工具的版本号会被配置的改动噪音淹没。

**它现在包含**（`home/.local/libexec/` 下 60+ 个自写运维脚本）：
`cs-*.sh`（CS 心跳/巡检/回收）、`error-watch.*`、`modelgo-followup`、
`snapshot-agent-configs.sh`、`weekly-reconcile.sh`、`fuel-report-mac.py` 等。

**可改进点**：README 首屏没写「哪些东西应该进来、哪些不该进来」的准入规则，
读的人无法判断「我写的新脚本该放这仓还是该单独开仓」。补一条准入规则即可。

## 全部 GitHub 仓库清单（33 个）

### 工具类 CLI（可独立发布的命令行工具）

| 仓 | 干什么 |
|---|---|
| `email-cli` | 多邮箱账号管理 CLI + TUI（本仓） |
| `lite-browser` | Agent 浏览器自动化 CLI + 自托管邮箱服务 |
| `path-guard` | PATH 命令诊断：定位遮蔽版本、悬空软链 |
| `facet` | Markdown 排版 CLI：教程/简历 → PDF、长图、演讲页 |
| `mlx-vlm-kit` | Apple Silicon 本地 VLM CLI：描述图片、问答、反推提示词 |
| `ai-sse-kit` | AI 流式接收工具包：SSE 分帧、协议适配 |
| `claude-usage-statusline` | Claude Code 状态栏：花费/上下文/限额预警 |
| `museav-cli` | MuseAV 出图中台 CLI |
| `free-imgbed` | 一个仓库当一台图床（jsDelivr 分发） |
| `wallpaper-generator` | 浏览器壁纸编辑器（多设备预设 + 水印） |
| `jianpu-editor` | 网页简谱编辑器 |
| `awesome-coding-plan` | AI 套餐/Token 价格对比 |
| `chat-mood-gen` | 仿微信/小红书的聊天氛围图生成器 |

### Agent Skill / 规则类

| 仓 | 干什么 |
|---|---|
| `dev-skills` | 不会写代码也能用 AI 协作（开分支/解冲突/提 PR/发版） |
| `writing-standard-skills` | 教 AI 把话说对（骨架→读者→语气→复读） |
| `ui-craft` | 让 coding agent 做出更好看的组件与页面 |
| `logo-brand-designer` | 项目品牌标识设计与验收 |
| `deadcode-reaper-skill` | 扫墓碑 skill、幽灵碎片、死代码 |
| `charmoji-sticker-skill` | 一张 IP 正面照 → 一整套微信表情素材 |
| `core-api` | 独立项目分析与 Geo HTTP API |

### DSH 插件 / Vite 插件

| 仓 | 干什么 |
|---|---|
| `dsh-bloom-theme` | DSH 主题插件：莫兰迪中国风配色、明暗双主题 |
| `dsh-llm-hub` | DeepSeek Harness 模型管理插件 |
| `dsh-museav-assets` | DSH 里的 MuseAV 独立工作台入口 |
| `nativecrew` | 多 Agent 团队工作台插件（fork） |
| `vite-plugin-agent-eyes` | Vite 运行时遥测：结构化日志、错误快照、Cookie 修复 |
| `vite-plugin-refresh-guard` | Vite 版本更新检测与刷新策略 |

### 内容 / 视觉 / 其他

| 仓 | 干什么 |
|---|---|
| `ai-orb` | 会表态的 AI 状态球（8 种生灵 + 8 种表情） |
| `typora-Bloom-theme` | Typora 主题集：24 套明暗主题 |
| `skillhub` | 本机 Agent Skill 控制面：扫描/诊断/审计/遥测/侧栏 |
| `kyvault` | 本地密钥库：AES-256-GCM 加密，凭别名取用 |
| `im-notify-kit` | 飞书/企微通知库（校验/重试/去重） |
| `webkubor` | 个人 GitHub 主页 |
| `webkubor.github.io` | 个人 Pages（旧项目跳转） |
| `dsh-purge` | dsh-purge 全量镜像（fork，上游即将删库） |
| `kyvault-qa-roundtrip-20261128-lbsd` | 临时 QA 仓（PRIVATE，可删） |

## 与 GitLab 仓的边界

GitLab 侧 54 个仓分三类：**公司业务**（modelgo-\* / ai-quality-platform / ai-skills，
`blocked-employer`）、**自有业务**（hym-\* / 聚光V3 / wecom-relay）、
**个人项目**（CortexOS / cs-app / skillhub / blog / novels / gham / supercli 等）。

跨平台公开的项目（工具 CLI、Agent Skill、插件）统一放 GitHub；私有与业务系统放 GitLab。
