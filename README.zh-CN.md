# Kiro Codex Review Kit

[English README](./README.md)

这是一个可复用的 Kiro 配置仓库，适合希望在团队内统一以下工作流的场景：

- 使用 Claude Opus 4.6 作为 Kiro 里的主实现 Agent
- 使用 Codex 对代码改动做独立审查
- 使用 Codex 对 `requirements.md`、`design.md`、`PRD` 等规格文档做独立审查
- 可选启用一个 `agentStop` hook，在会话结束时提醒 Kiro 自动调用正确的 reviewer

这个仓库可以安全提交到 GitHub，因为它不包含：

- 个人 token
- 私有服务地址
- 用户完整的 `~/.kiro/settings/mcp.json`

## 仓库包含什么

- `codex-reviewer`
  - 对当前未提交的代码改动执行 `codex review --uncommitted`
- `codex-spec-reviewer`
  - 对指定规格文档执行 `codex exec`
- `opus-codex-pair`
  - 主 Kiro agent。代码改动会路由到 `codex-reviewer`，规格文档改动会路由到 `codex-spec-reviewer`
- `codex-review-on-agent-stop`
  - 可选 hook。在 agent 回合结束时提醒当前 agent 调用合适的 reviewer
- `codex` MCP 片段
  - 为 Kiro 注册本地 `codex mcp-server`，不会覆盖你原有的其他 MCP 配置

## 前置条件

- 已安装 Kiro
- 已安装 Codex CLI，并且在 `PATH` 中可用
- 已完成 Codex CLI 登录

本地检查：

```bash
kiro --version
codex --version
codex login status
```

## 安装

在仓库根目录执行：

```bash
bash install.sh
```

安装脚本会做这些事：

- 复制 agents 到 `~/.kiro/agents`
- 复制 hooks 到 `~/.kiro/hooks`
- 复制脚本到 `~/.kiro/scripts`
- 如果本机有 `jq`，把 `codex` MCP 配置合并到 `~/.kiro/settings/mcp.json`
- 如果本机没有 `jq`，生成一个手动合并示例到 `~/.kiro/settings/mcp.codex.example.json`
- 覆盖已有文件前，先生成带时间戳的备份

安装完成后：

1. 重启 Kiro，或执行 `Reload Window`
2. 在 Kiro 中选择 `opus-codex-pair` 作为主 agent

## 使用方式

### 审查代码改动

在 Kiro 中：

```text
Invoke codex-reviewer for the current code changes.
```

或者直接用命令行：

```bash
bash ~/.kiro/scripts/codex-review.sh
```

### 审查规格文档

在 Kiro 中：

```text
Invoke codex-spec-reviewer for requirements.md
```

或者直接用命令行：

```bash
bash ~/.kiro/scripts/codex-spec-review.sh requirements.md
```

如果没有显式传入路径，脚本会尝试自动推断一个明显的 spec 文件，例如：

- `requirements.md`
- `spec.md`
- `prd.md`
- `design.md`
- `architecture.md`
- `proposal.md`

如果命中了多个候选文件，脚本会停止并要求你显式传入路径。

## 仓库结构

```text
templates/kiro/
  agents/
  hooks/
  scripts/
  settings/
install.sh
```

## 团队落地建议

推荐的团队推广方式：

1. 将这个仓库放到团队 GitHub 组织下
2. 团队成员 clone 仓库
3. 每个人执行 `bash install.sh`
4. 重启 Kiro
5. 在需要 Codex 质量门禁的任务中统一使用 `opus-codex-pair`

## 安全说明

- 不要把你个人的 `~/.kiro/settings/mcp.json` 直接提交进来
- 不要把任何私有 MCP 凭证写进这个仓库
- 本仓库只提供一个本地 `codex` MCP 配置片段
- 安装脚本在覆盖已有文件前会自动备份

## 发布建议

推送到 GitHub 前后，你还可以继续补充：

- `LICENSE`
- `CONTRIBUTING.md`
- 团队内部的使用示例
- 项目级 `AGENTS.md` 片段

## 验证方法

安装完成后，下面两个命令应该可用：

```bash
bash ~/.kiro/scripts/codex-review.sh
bash ~/.kiro/scripts/codex-spec-review.sh requirements.md
```

如果 Codex 命令能够启动但无法连通后端，请检查：

- 网络是否可访问
- `codex login status` 是否正常
- 公司代理或安全软件是否阻断了请求
