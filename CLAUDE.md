# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 语言

始终使用中文回复。所有对话、解释和代码注释都应使用中文。

## Project Status

This is a fresh project directory. No source code or build configuration has been initialized yet. The project has not been initialized as a git repository locally.

## GitHub 集成

本机已使用 HTTPS Token 绑定 GitHub 账户 **SUNXLYTEST**（sunxlytest@163.com）。
- 认证方式：HTTPS + Personal Access Token（存储在 `~/.git-credentials`）
- Token 已包含 `repo` 权限，支持私有仓库操作
- SSH 公钥已注册到 GitHub（此环境 SSH 端口 22 被屏蔽，无法使用 SSH 协议）
- 克隆仓库请使用 HTTPS 链接：`git clone https://github.com/SUNXLYTEST/<repo>.git`
- 现有仓库：`git-demo`（私有）、`gittest`（公开）

## Installed Skills

项目安装了以下 Claude Code Skills，可通过 `/skill-name` 调用（技能存储在 `.agents/skills/` 和 `.claude/skills/` 下）：

| 技能 | 目录 | 用途 |
|------|------|------|
| docker-expert | `.claude/skills/docker-expert/` | Docker 容器化（Dockerfile、Compose、安全加固） |
| find-skills | `.claude/skills/find-skills/` | 搜索和安装更多技能，`npx skills find <query>` / `npx skills add <package>` |
| banner-creator | `.agents/skills/banner-creator/` | 创建横幅/海报图片 |
| travel-planner | `.agents/skills/travel-planner/` | 旅行规划 |
| lan-monitor | `.agents/skills/lan-monitor/` | 局域网设备监控 |
| skill-creator | `.agents/skills/skill-creator/` | 创建和评测新技能 |
| hello-world | `.agents/skills/hello-world/` | 简单示例技能 |

## 项目结构

```
myproject/
├── CLAUDE.md              # 本文件
├── skills-lock.json       # 技能安装清单（含版本哈希）
├── .claude/               # Claude Code 配置目录
│   ├── settings.json      # 全局设置（尚未创建）
│   └── skills/            # 技能符号链接和配置
├── .agents/               # 技能源代码目录
│   └── skills/
│       ├── banner-creator/
│       ├── hello-world/
│       ├── lan-monitor/
│       ├── skill-creator/
│       └── travel-planner/
└── memory/                # （项目级记忆目录）
```

## 初始化项目的典型步骤

当前项目尚未初始化，如需使用 `git`：

```bash
git init
```

并创建 `.gitignore` 文件。

## 环境说明

- 操作系统：Ubuntu 24.04 (Noble Numbat)
- Shell：bash
- Git：已安装 v2.43.0，已绑定 GitHub
- 无 sudo 权限
