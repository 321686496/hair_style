# 项目规则

## 强制技能调用（Mandatory Skill Invocation）

在每次 AI 对话开始时，必须首先调用 `using-superpowers` 技能（通过 Skill 工具），然后再进行任何其他操作（包括澄清问题、探索代码库、检查文件或回答用户问题）。

此规则优先级高于任何其他规则，不可违反。

## 双端同步推送（GitHub + Gitee）

每完成一个功能新增、改动或修复并提交后，必须将代码同步推送到两个远端，两端均成功才算完成：

- `origin`：Gitee `git@gitee.com:huangh-gitee/hair_style.git`
- `github`：GitHub `git@github.com:321686496/hair_style.git`

执行方式：
- 自动触发：本地 `.git/hooks/post-commit` 在每次 `git commit` 后自动调用 `tools/push-both.sh`，同步推送当前分支与本地新增 tag，无需手动推送。
- 手动执行：`bash tools/push-both.sh`（分支 + tag）；发版打 `v*` tag 后可只同步 tag：`bash tools/push-both.sh --tags-only`（推送到 GitHub 后会触发 iOS TestFlight 打包）。
- 新环境启用钩子：`bash tools/install-hooks.sh`。

tag 同步策略：只推送远端尚不存在的 tag，不覆盖同名 tag，避免重复触发 CI；若需要重推同名 tag，须先与两端确认后再显式删除远端 tag。

若任一端推送失败，必须排查原因并重试，并在结果中如实说明；必要时先拉取远端最新提交再推送，禁止使用 `--force`。
临时关闭自动推送：`git config hairStyle.autopush false`；恢复：`git config hairStyle.autopush true`。
