# Codex 云端配置（Geozyy fork）

本仓库保留上游 `skills/` 为唯一源码，`.agents/skills/` 中的 Git 符号链接指向各原始目录（包括 nature-shared）。原有 Codex plugin marketplace 配置不变。

## 首次配置

1. 在 [Codex](https://chatgpt.com/codex) 中授权 GitHub 仓库 Geozyy/nature-skills，选择 main。
2. 创建或编辑 Cloud Environment。若界面支持自定义 setup/install script，填写：

   ```bash
   bash scripts/setup-codex-cloud.sh
   ```

3. 若支持 maintenance script，也填写同一条命令，以便缓存恢复后校验并同步链接。
4. 新建任务并选择该仓库及环境。当前链接已提交到 Git，即使不提供 setup 入口，也可尝试直接调用技能；如未发现技能，明确要求读取原始 `skills/<目录>/SKILL.md`。

脚本无需网络、sudo、rsync 或额外 Python 包，不执行 git pull，不修改原始技能，不覆盖冲突文件。Linux 云端 Git checkout 应保留符号链接。如果 checkout 不支持符号链接，脚本会报告冲突而不是强制覆盖。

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
