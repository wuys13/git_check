# git_check

一个 [Claude Code](https://docs.anthropic.com/en/docs/claude-code) Skill，通过 `/git_check` 命令对当前 Git 仓库进行全面健康检查，并输出格式化的终端报告。

## 功能特性

- **7 大检查板块** — 仓库概览、配置检查、体积统计、最新提交、当前变更、安全检查、分支状态
- **AI 变更摘要** — 自动分析 staged/unstaged 差异，生成自然语言摘要
- **安全分级** — 对敏感文件进行 `[严重]` / `[警告]` / `[提示]` 三级标注
- **双语支持** — 根据对话上下文自动选择中文或英文，默认中文
- **自动创建 .gitignore** — 检测到缺失时自动生成（基于项目类型），是唯一的写操作
- **并行采集** — 7 组检查命令并行执行，最大化速度
- **边界处理** — 空仓库、无远程、浅克隆、detached HEAD 等均有优雅降级

## 报告样例

```
═══════════════════════════════════════════════════════
  Git 仓库健康报告 / Git Repository Health Report
  生成时间: 2025-01-15 14:30:00
═══════════════════════════════════════════════════════

A. 仓库概览 / Repository Overview
───────────────────────────────────────────────────────
  仓库名称      : my-project
  当前分支      : main
  远程地址      : git@github.com:user/my-project.git
  总提交数      : 128

B. 配置检查 / Configuration Check
───────────────────────────────────────────────────────
  .gitignore    : 存在 (25 条规则)
  覆盖情况      : Node.js 项目 — 已覆盖 node_modules, dist, .env
  .gitattributes: 缺失
  Git LFS       : 未启用

C. 体积统计 / Size Statistics
───────────────────────────────────────────────────────
  工作目录      : 12M
  .git 目录     : 4.5M
  已跟踪文件    : 86
  大文件        : 1 个 (>1MB)
    ./assets/logo.png  2.3M

D. 最新提交 / Latest Commit
───────────────────────────────────────────────────────
  哈希值  : a1b2c3d
  作者    : Alice
  日期    : 2025-01-15 14:00:00
  信息    : fix: resolve login redirect loop
  统计    : 3 files changed, 12 insertions, 5 deletions

E. 当前变更 / Current Changes
───────────────────────────────────────────────────────
  已暂存    : 2 个文件
  未暂存    : 1 个文件
  未跟踪    : 0 个文件

  AI 变更摘要:
  已暂存的变更修改了 src/auth.ts 和 src/router.ts，修复了
  登录后重定向循环的问题。未暂存的变更在 README 中更新了
  相关文档说明。

F. 安全检查 / Security Check
───────────────────────────────────────────────────────
  [提示] .gitignore 未覆盖 *.pem 模式

G. 分支状态 / Branch Status
───────────────────────────────────────────────────────
  上游同步      : 领先 2 个提交
  本地分支      : 4
  可清理分支    : 1
  暂存区(stash) : 0
  近期活跃分支:
    main      (2 hours ago)
    feature-x (1 day ago)
    dev       (3 days ago)

═══════════════════════════════════════════════════════
  提示: 有 1 个已合并分支可以清理。
═══════════════════════════════════════════════════════
```

## 安装

### 方式一：自动安装（推荐）

```bash
git clone https://github.com/Shuaiwen-Steve/git_check.git
cd git_check
bash install.sh
```

### 方式二：手动安装

```bash
mkdir -p ~/.claude/skills/git_check
cp skill/SKILL.md ~/.claude/skills/git_check/SKILL.md
```

### 卸载

```bash
bash install.sh --uninstall
```

## 使用方式

在 Claude Code 中使用以下任意方式触发：

- `/git_check` — 直接调用 Skill
- `@git_check` — 在对话中 @ 提及
- 输入关键词：`git check`、`git health`、`repo check`、`仓库检查`、`仓库体检`、`git体检`、`Git健康检查` 等

触发后，Skill 会自动对当前目录的 Git 仓库执行健康检查并输出报告。

## 项目结构

```
git_check/
├── README.md          # 项目文档
├── LICENSE            # MIT 许可证
├── .gitignore         # Git 忽略规则
├── install.sh         # 安装/卸载脚本
└── skill/
    └── SKILL.md       # Skill 核心定义文件
```

## 前置要求

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)
- [Git](https://git-scm.com/) 2.x+

## 许可证

[MIT](LICENSE) - Yushuai Wu
