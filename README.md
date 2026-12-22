# Personal Agent Skills (`lqhl/skills`)

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](https://github.com/the-shop/mitnc/blob/main/LICENSE)

个人维护的跨 Agent 全局技能仓库，兼容 **AGY (Antigravity)**、**Pi**、**Codex**、**Claude Code** 等遵循 `SKILL.md` 规范的 AI 编码代理。

## 技能列表

| Skill | 路径 | 职责 |
|---|---|---|
| `colab` | `skills/colab/SKILL.md` | 使用 `google-colab-cli` (`colab`) + `rsync` 按需调用 Google Colab 云端 GPU/TPU 算力 |
| `gdrive` | `skills/gdrive/SKILL.md` | 使用 `rclone` (`gdrive:`) 读写、同步、查询与管理 Google Drive 云盘 |
| `gcp` | `skills/gcp/SKILL.md` | 使用 `gcloud` 管理 Google Cloud 项目、Gemini API、Cloud Run 及账单/残留资源审计 |

## 安装与管理

### 方式 1：本地开发软链（推荐，改完即刻对所有 Agent 生效）

```bash
git clone git@github.com:lqhl/skills.git ~/workspace/skills
cd ~/workspace/skills
./scripts/link.sh
```

脚本会幂等地为 `skills/*` 创建软链：
- `~/.agents/skills/<name> -> <repo>/skills/<name>`（AGY / Pi / Codex 自动发现）
- `~/.claude/skills/<name> -> ../../.agents/skills/<name>`（Claude Code 自动发现）

卸载本仓库链接（不会动 `npx skills` 管理的第三方技能）：

```bash
./scripts/link.sh --unlink
```

### 方式 2：通过 `npx skills` 安装到其他机器

```bash
npx skills add lqhl/skills
```

## 目录规范

```text
.
├── README.md
├── scripts/
│   └── link.sh
└── skills/
    ├── colab/SKILL.md
    ├── gdrive/SKILL.md
    └── gcp/SKILL.md
```

新增 skill 时，在 `skills/<name>/SKILL.md` 下编写（YAML frontmatter 中 `name` 与目录名保持一致），然后重新运行 `./scripts/link.sh` 即可。
