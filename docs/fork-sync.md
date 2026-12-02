# Fork 同步与备份

本仓库的 `origin` 指向个人 fork，`upstream` 指向原项目。使用以下入口同步：

```bash
git sync
```

当前仓库已配置本地 Git 别名，等价于 `bash scripts/sync-upstream.sh --push-backup`，默认先将备份推送到 fork，再合并。别名仅对当前仓库生效，不随克隆传播；新克隆可执行一次：

```bash
git config --local alias.sync '!bash "$(git rev-parse --show-toplevel)/scripts/sync-upstream.sh" --push-backup'
```

只需本地备份时可直接运行 `bash scripts/sync-upstream.sh`。

脚本要求当前位于 `main` 且工作区干净，拉取 `upstream/main` 后，在合并前创建 `backup/main-before-upstream-<UTC时间>-<提交号>` 分支。使用 merge 保留 fork 的提交历史，不自动推送 main。原项目没有新提交时不创建备份。

希望备份同时保存在 GitHub fork 中：

```bash
bash scripts/sync-upstream.sh --push-backup
```

备份推送失败会停止，不继续合并。备份分支只保存已提交内容，不包含忽略的数据库、密钥、配置或未提交文件。

发生冲突时，解决冲突后提交，或使用 `git merge --abort` 取消本次合并。完成同步后检查差异并运行适用的测试，确认后自行 `git push origin main`。

查看备份或从备份创建恢复分支：

```bash
git branch --list 'backup/*'
git switch -c restore-before-sync backup/<实际备份分支名>
```

GitHub 网页的 Sync fork 按钮不会运行本地脚本。需要保证每次同步都有该备份时，应统一使用本脚本。备份默认长期保留，按需手动清理。

首次配置原项目（已配置则无需重复）：

```bash
git remote add upstream https://github.com/Rion-Wu-tech/wechat-intelligence-hub.git
```
