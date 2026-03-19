---
name: git_check
description: "Comprehensive Git repository health check that outputs a formatted terminal report. MUST trigger when: user says @git_check, git check, git-check, git health, git report, repo check, repo health, 仓库检查, 仓库体检, git体检, Git健康检查, repository health check, git status report, git repo summary. Do NOT trigger on: general git commands, git commit, git push, git merge, code review, pull request review, or questions about specific git operations."
---

# Git Repository Health Check

Perform a comprehensive health check on the current Git repository and output a formatted terminal report.

## Critical Rules

1. **Read-only by default.** The only exception: auto-create `.gitignore` when missing (see Phase 1.5).
2. **Parallel execution**: Run all Bash groups in a single parallel message.
3. **Language**: Detect from conversation context. **Default to Chinese (中文) if unclear.**
4. **Error resilience**: Handle edge cases (empty repos, no remote, detached HEAD, shallow clones) gracefully.
5. **Platform awareness**: Use macOS/Linux compatible commands.

## Phase 1: Gather Data (3 parallel calls)

Run these 3 groups **simultaneously in one message**:

**Group A — Repo Info + Config + Branches:**
```bash
git rev-parse --is-inside-work-tree 2>/dev/null || { echo "NOT_GIT_REPO"; exit 0; }
echo "===BASIC==="
basename "$(git rev-parse --show-toplevel)"
git branch --show-current 2>/dev/null || git rev-parse --short HEAD
git remote get-url origin 2>/dev/null || echo "NO_REMOTE"
git rev-list --count HEAD 2>/dev/null || echo "0"
git rev-parse --is-shallow-repository 2>/dev/null
echo "===CONFIG==="
if [ -f .gitignore ]; then echo "EXISTS"; wc -l < .gitignore; cat .gitignore; else echo "MISSING"; fi
echo "===PROJECT_TYPE==="
[ -f package.json ] && echo "node"
[ -f requirements.txt ] || [ -f setup.py ] || [ -f pyproject.toml ] && echo "python"
[ -f Cargo.toml ] && echo "rust"
[ -f go.mod ] && echo "go"
[ -f pom.xml ] || [ -f build.gradle ] && echo "java"
[ -f Gemfile ] && echo "ruby"
[ -f Package.swift ] && echo "swift"
echo "===BRANCHES==="
git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null || echo "NO_UPSTREAM"
git branch --sort=-committerdate --format='%(refname:short) %(committerdate:relative)' 2>/dev/null | head -5
echo "===BRANCH_COUNT==="
git branch 2>/dev/null | wc -l | tr -d ' '
```

**Group B — Structure Analysis + Security:**
```bash
echo "===UNIGNORED==="
git ls-files --others --directory --exclude-standard 2>/dev/null | head -20
echo "===TRACKED_SUSPECT==="
git ls-files 2>/dev/null | grep -iE '(^|/)(__pycache__|node_modules|\.next|dist/|build/|target/|vendor/bundle|\.pytest_cache|\.mypy_cache|coverage/)' | head -10
echo "===SECURITY==="
git ls-files 2>/dev/null | grep -iE '\.(env|pem|key|p12|pfx|keystore|jks|credentials|secret|token|passwd|password)$|id_rsa|id_ed25519|id_dsa|\.env\.' || echo "NO_SENSITIVE_TRACKED"
git diff --cached --name-only 2>/dev/null | grep -iE '\.(env|pem|key|p12|pfx|keystore|jks|credentials|secret|token|passwd|password)$|id_rsa|id_ed25519|id_dsa|\.env\.' || echo "NO_SENSITIVE_STAGED"
```

**Group C — Latest Commit + Changes:**
```bash
echo "===COMMIT==="
git log -1 --format="%H%n%an%n%ai%n%s" 2>/dev/null || echo "NO_COMMITS"
git diff --stat HEAD~1..HEAD 2>/dev/null || echo "FIRST_COMMIT"
echo "===CHANGES==="
git diff --cached --name-status 2>/dev/null
echo "---STAGED_END---"
git diff --name-status 2>/dev/null
echo "---UNSTAGED_END---"
git ls-files --others --exclude-standard 2>/dev/null
echo "---UNTRACKED_END---"
git diff --cached 2>/dev/null | head -200
echo "---DIFF_END---"
git diff 2>/dev/null | head -200
```

If Group A shows `NOT_GIT_REPO`, output "当前目录不是 Git 仓库。" and stop.

## Phase 1.5: .gitignore Intelligence

Based on Group A (config + project type) and Group B (structure analysis):

**If .gitignore is MISSING:**
1. Start from the universal template below
2. Append project-type-specific rules
3. Check Group B's unignored directories — add any common build/cache dirs found there
4. Write the file, report what was created

**If .gitignore EXISTS:**
1. Check Group B's unignored directories for known ignorable patterns (node_modules/, __pycache__/, dist/, .venv/, etc.)
2. Check Group B's tracked suspects for files that shouldn't be tracked
3. If issues found, list suggested additions in the report

**Universal template** (always included when creating):
```
# OS
.DS_Store
Thumbs.db

# Editor / IDE
.vscode/
.idea/
*.swp
*.swo
*~

# Secrets
.env
.env.*
*.pem
*.key
*.p12
*.pfx
credentials.json
```

**Type-specific additions**: node (`node_modules/`, `dist/`, `build/`, `.next/`, `coverage/`), python (`__pycache__/`, `*.pyc`, `.venv/`, `venv/`, `*.egg-info/`, `.pytest_cache/`, `.mypy_cache/`), rust (`target/`, `**/*.rs.bk`), go (`vendor/`), java (`target/`, `build/`, `*.class`, `*.jar`, `.gradle/`), ruby (`vendor/bundle/`, `.bundle/`, `*.gem`, `coverage/`), swift (`.build/`, `DerivedData/`, `*.xcodeproj/xcuserdata/`).

## Phase 2: Format Report

```
═══════════════════════════════════════════════════════
  Git 仓库健康报告
  生成时间: {timestamp}
═══════════════════════════════════════════════════════

A. 仓库概览
───────────────────────────────────────────────────────
  仓库名称      : {name}
  当前分支      : {current_branch}
  远程地址      : {remote_url}
  总提交数      : {count}

B. .gitignore 分析
───────────────────────────────────────────────────────
  状态          : {存在 (N 条规则) / 缺失 → 已自动创建}
  项目类型      : {type}
  未忽略目录    : {unignored dirs from structure analysis, or "无"}
  已跟踪问题    : {tracked suspects, or "无"}
  建议追加      : {suggested rules, or "覆盖良好"}

C. 最新提交
───────────────────────────────────────────────────────
  哈希值  : {short_hash}
  作者    : {author}
  日期    : {date}
  信息    : {subject}
  统计    : {files changed, insertions, deletions}

D. 当前变更
───────────────────────────────────────────────────────
  已暂存    : {count} 个文件
  未暂存    : {count} 个文件
  未跟踪    : {count} 个文件

  AI 变更摘要:
  {Concise summary of changes. "工作区干净。" if none.}

E. 安全检查
───────────────────────────────────────────────────────
  [严重] {sensitive file about to be committed}
  [警告] {sensitive file already tracked}
  {Or: "未发现安全问题。"}

F. 分支状态
───────────────────────────────────────────────────────
  上游同步      : {领先 X / 落后 Y / 已同步 / 无上游}
  本地分支      : {count}
  近期活跃:
    {branch1}  ({relative_time})
    ...

═══════════════════════════════════════════════════════
  {Summary line}
═══════════════════════════════════════════════════════
```

## Phase 3: Summary

- CRITICAL: `严重: {n} 个敏感文件即将被提交！`
- WARNING: `警告: 发现 {n} 个已跟踪的敏感文件。`
- .gitignore issues: `建议: .gitignore 需要补充规则，见 B 板块。`
- All good: `所有检查已通过，仓库状态良好。`

## Edge Cases

- **Not a git repo**: "当前目录不是 Git 仓库。" and stop.
- **Empty repo (no commits)**: Skip C, D, F. Show "暂无提交".
- **No remote**: Show "未配置远程仓库", skip upstream in F.
- **Detached HEAD**: Show commit hash as branch.
- **Shallow clone**: Note "浅克隆" in A.
