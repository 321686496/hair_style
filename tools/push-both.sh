#!/usr/bin/env bash
# 双端同步推送：Gitee(origin) + GitHub(github)
# 用法：bash tools/push-both.sh [--force]
#   --force  忽略 hairStyle.autopush 开关，强制推送

set -u

ROOT="$(git rev-parse --show-toplevel)" || exit 1
cd "$ROOT" || exit 1

if [ "${1:-}" != "--force" ]; then
  AUTO="$(git config --get --bool hairStyle.autopush 2>/dev/null || echo true)"
  if [ "$AUTO" = "false" ]; then
    echo "[push-both] hairStyle.autopush=false，跳过自动推送"
    exit 0
  fi
fi

BRANCH="$(git symbolic-ref --short HEAD 2>/dev/null)"
if [ -z "$BRANCH" ]; then
  echo "[push-both] 当前处于 detached HEAD，无法确定目标分支，已跳过" >&2
  exit 1
fi

LOCK="$ROOT/.git/push-both.lock"
if [ -e "$LOCK" ]; then
  echo "[push-both] 已有推送任务在执行，跳过本次重复触发"
  exit 0
fi
touch "$LOCK"
trap 'rm -f "$LOCK"' EXIT

RESULTS=""
FAILED=0
for REMOTE in origin github; do
  URL="$(git remote get-url "$REMOTE" 2>/dev/null || true)"
  if [ -z "$URL" ]; then
    echo "[push-both] 跳过 $REMOTE：未配置 remote"
    RESULTS="$RESULTS $REMOTE=SKIP"
    continue
  fi
  echo "[push-both] 推送到 $REMOTE ($URL) [$BRANCH] ..."
  if git push "$REMOTE" "HEAD:refs/heads/$BRANCH"; then
    RESULTS="$RESULTS $REMOTE=OK"
  else
    RESULTS="$RESULTS $REMOTE=FAILED"
    FAILED=1
  fi
done

echo "[push-both] 结果:$RESULTS"
if [ "$FAILED" -ne 0 ]; then
  echo "[push-both] 存在推送失败的远端，请排查后重试" >&2
fi
exit "$FAILED"
