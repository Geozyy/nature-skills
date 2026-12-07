# Codex 云端配置（Geozyy fork）

本仓库在同一个 Codex 环境中提供 Nature Skills 与 ARS-Codex。Nature 源码仍在 `skills/`；ARS 源码通过固定版本 Git 子模块保存在 `vendor/academic-research-skills-codex/`。两套技能通过 `.agents/skills/` 暴露，原有插件配置不变。

## 首次配置

1. 在 [Codex](https://chatgpt.com/codex) 中授权 GitHub 仓库 Geozyy/nature-skills，选择 main。
2. 创建或编辑 Cloud Environment。若界面支持自定义 setup/install script，填写：

   ```bash
   bash scripts/setup-codex-cloud.sh
   ```

3. 若支持 maintenance script，也填写同一条命令，以便缓存恢复后校验并同步链接。
4. 新建任务并选择该仓库及环境。Nature 链接已提交到 Git；ARS 需要先初始化子模块。若无 setup 入口，可在任务中执行初始化命令（需要访问 GitHub），再显式读取技能路径；原生发现可能要新会话。

首次初始化 ARS 或固定版本变化时，setup 需要 GitHub 网络访问；已初始化且版本一致时无需网络。脚本不需要 sudo、rsync 或额外 Python 包，不执行 git pull，不修改原始技能，不覆盖冲突文件。Linux 云端 Git checkout 应保留符号链接。如果 checkout 不支持符号链接，脚本会报告冲突而不是强制覆盖。

## 验证

```bash
bash scripts/setup-codex-cloud.sh --check
```

示例提示：请使用 nature-polishing，先读取其 SKILL.md 和必要共享规则，再润色我提供的学术段落，不改变数据与科学含义。

文件路径验证不等于宿主已实际加载全部技能。请在新任务中测试原生选择器或显式调用，并核对实际读取的技能路径。若技能过多导致宿主截断元数据，使用明确名称或原始路径。

## 同步上游

在 GitHub fork 页面使用 Sync fork / Update branch，保留本 fork 的适配提交；如有合并冲突请先处理，不要丢弃本地提交。也可在本地执行：

```bash
git remote -v
# 若尚未设置 upstream：
git remote add upstream https://github.com/Yuan1z0825/nature-skills.git
git fetch upstream
git switch main
git merge upstream/main
bash scripts/setup-codex-cloud.sh
bash scripts/setup-codex-cloud.sh --check
git status --short
# 若链接有变化，审查后提交：
git add -A -- .agents/skills
git diff --cached --quiet || git commit -m "Sync Codex skill links"
git push origin main
```

既有技能内容变化会通过链接立即生效；新增/删除技能时 setup 会补齐/清除对应的自有链接。无关文件、插件、原始安装脚本均保持原样。不要用强制同步覆盖 fork 自有提交。此配置不自动追踪上游，确保每次任务使用选定的提交。

## 可选运行依赖

写作技能通常只依赖指令；绘图、文档生成、PDF、文献检索、MCP 等按各技能说明安装所需依赖。网络访问及 API key 由环境设置或对应服务单独授权；不要把密钥写入仓库。此仓库为公开 fork，不要提交未公开论文或科研数据。

官方参考：[Skills](https://developers.openai.com/codex/skills) · [Cloud environments (legacy)](https://developers.openai.com/codex/cloud/environments)。

## ARS-Codex（第二套技能）

- 来源：[Imbad0202/academic-research-skills-codex](https://github.com/Imbad0202/academic-research-skills-codex)
- 初始固定版本：3.24.5+codex.1，提交 `d300ddcccb3d0de6ea76c27b41b1c3da775e3d4b`。后续以 Git 子模块记录的 commit 为准。
- 许可证：CC BY-NC 4.0（保留原始署名及许可证，注意非商业使用限制）。
- 单一入口：`$academic-research-suite`，包含 deep-research、academic-paper、academic-paper-reviewer、academic-pipeline、sr-screener、experiment-agent 六类工作流。
- 与 Nature Skills 可一起调用；例如先用 ARS 规划论文，再用 nature-writing / nature-polishing 润色。没有复制或启用 ARS 的项目配置、hooks、模型覆盖、外部 API 或固定 agent 拓扑。

首次运行 setup 时需要 GitHub 下载子模块；如果环境有缓存且子模块已正确初始化，重复运行不会重新联网。若 setup 报错，请先检查 GitHub 连通性；`--check` 不下载也不写入文件。默认共 26 个技能目录（25 个任务入口及 nature-shared 支持包）。

### 独立更新 ARS

在本地或允许 GitHub 网络的环境中执行以下命令，审查版本和变更后提交新的固定版本：

```bash
git submodule update --init -- vendor/academic-research-skills-codex
git -C vendor/academic-research-skills-codex fetch origin main
git -C vendor/academic-research-skills-codex log -1 --oneline FETCH_HEAD
# 审查新提交后再切换：
git -C vendor/academic-research-skills-codex checkout --detach FETCH_HEAD
git add vendor/academic-research-skills-codex
bash scripts/setup-codex-cloud.sh --check
git commit -m "Update pinned ARS-Codex version"
git push origin main
```

无需 fork 第二套仓库。不要将未审核的最新分支设为每次任务自动更新的来源。
