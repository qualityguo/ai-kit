# ai-kit

一份 skill + MCP 配置，服务多个 agent 工具（OpenCode / ZCode / Claude Code / WorkBuddy / deepseekharness）。

## 结构

```
ai-kit/
├── skills/                  ← 唯一事实源：33 个 skill（SKILL.md 开放格式）
├── config/opencode.jsonc    ← OpenCode 全局配置（skills 数组 + instructions + MCP）
├── docs/debug-port.md       ← debug-port 调试助手全局约定（被 opencode.jsonc 引用）
├── install.sh               ← 一键分发（symlink，幂等；含 debug-port -> ~/.local/bin）
└── README.md
```

## 安装（新机器 / 重新分发）

```bash
git clone <本仓库url> ~/ai-kit
~/ai-kit/install.sh
```

配置热生效，无需重启各工具。

## 各工具如何读到这份 skill

| 工具 | 读到路径 | 方式 |
|---|---|---|
| OpenCode | `~/ai-kit/skills`（config 的 skills 数组直连）| 原生配置数组 |
| ZCode | `~/.agents/skills -> ai-kit/skills` | 兼容路径 symlink（官方文档确认支持）|
| Claude Code | `~/.claude/skills -> ai-kit/skills` | symlink |
| WorkBuddy | `~/.workbuddy/skills -> ai-kit/skills` | symlink |
| deepseekharness | 未定 | 装好确认发现路径后，在 install.sh 加一行 link_dir |

**原则：每个工具只给一条路径。** ZCode 已通过 `~/.agents/skills` 覆盖，不要再链 `~/.zcode/skills`，否则同 ID 注册两次。

## 日常使用

- **加新 skill**：放进 `skills/<name>/SKILL.md`（frontmatter 用 `name` + `description`），各工具自动发现，无需跑 install.sh（整目录 symlink）。
- **更新**：一处 `git pull`，所有工具生效。
- **项目级覆盖**：项目里建 `.agents/skills/`（跨工具互操作路径，OpenCode + ZCode 都认），用同名 ID 即可覆盖全局版。
- **MCP**：统一改 `config/opencode.jsonc`。`debug-port` 的 command 指向 `~/.local/bin/debug-port`。二进制的**正规安装方式**：debug-port 已在 GitHub 公开发布（Releases 滚动 latest），免 clone 直装 `curl -fsSL https://raw.githubusercontent.com/qualityguo/debug-port/main/scripts/install.sh | bash`；仓库内更新用 `just artifact`（Release 直链）或 `just artifact-main`（未发布构建，需 gh 登录）。本脚本仅在无安装时回退为 symlink 到 checkout（默认 `~/debug-port`，`DEBUG_PORT_DIR` 可指定）。

## 跨工具注意事项

- frontmatter 尽量只写 `name` + `description`（agentskills.io 通用规范）；`disable-model-invocation` 是部分工具私有字段，其他工具会忽略——标了这个字段的 skill（如 to-spec、triage 等手动流程）在其他工具里可能变成自动可见。
- SKILL.md 正文保持工具无关：不要引用某家的工具名（如 `tools.opencode.*`、`@skill-id`）。
- `.skill-lock.json`（`skills` CLI 管理器状态）仍在 `~/.agents/` 下，经 symlink 解析，无需迁移。
