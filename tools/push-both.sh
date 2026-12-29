#!/usr/bin/env bash
# 双端同步推送：Gitee(origin) + GitHub(github)，同时同步本地 tag
# 用法：bash tools/push-both.sh [--force] [--tags-only]
#   --force      忽略 hairStyle.autopush 开关，强制触发（不会使用 git push --force）
#   --tags-only  仅同步 tag，不推送当前分支（发版打 tag 后使用）

set -u

ROOT="$(git rev-parse --show-toplevel)" || exit 1
cd "$ROOT" || exit 1

FORCE=0
TAGS_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --tags-only) TAGS_ONLY=1 ;;
    *)
      echo "[push-both] 未知参数：$arg" >&2
      exit 1
      ;;
  esac
done

if [ "$FORCE" -ne 1 ]; then
  AUTO="$(git config --get --bool hairStyle.autopush 2>/dev/null || echo true)"
  if [ "$AUTO" = "false" ]; then
    echo "[push-both] hairStyle.autopush=false，跳过自动推送"
    exit 0
  fi
fi

BRANCH=""
if [ "$TAGS_ONLY" -ne 1 ]; then
  BRANCH="$(git symbolic-ref --short HEAD 2>/dev/null)"
  if [ -z "$BRANCH" ]; then
    echo "[push-both] 当前处于 detached HEAD，无法确定目标分支；如需仅推 tag 请使用 --tags-only" >&2
    exit 1
  fi
fi

LOCK="$ROOT/.git/push-both.lock"
if [ -e "$LOCK" ]; then
  echo "[push-both] 已有推送任务在执行，跳过本次重复触发"
  exit 0
fi
touch "$LOCK"
trap 'rm -f "$LOCK"' EXIT

LOCAL_TAGS="$(git tag --list)"

sync_tags() {
  local REMOTE="$1"
  if [ -z "$LOCAL_TAGS" ]; then
    echo "[push-both] $REMOTE 无本地 tag 需要同步"
    return 0
  fi

  local REMOTE_TAGS REFS=() TAG LOCAL_SHA REMOTE_SHA
  # git ls-remote --tags --refs 输出：<sha>\trefs/tags/<name>
  REMOTE_TAGS="$(git ls-remote --tags --refs "$REMOTE" 2>/dev/null | sed 's#\trefs/tags/#\t#' || true)"

  while IFS= read -r TAG; do
    [ -z "$TAG" ] && continue
    LOCAL_SHA="$(git rev-parse "refs/tags/$TAG")"
    REMOTE_SHA="$(printf '%s\n' "$REMOTE_TAGS" | awk -v t="$TAG" '$2==t {print $1; exit}')"
    if [ -z "$REMOTE_SHA" ]; then
      REFS+=("refs/tags/$TAG:refs/tags/$TAG")
    elif [ "$REMOTE_SHA" != "$LOCAL_SHA" ]; then
      echo "[push-both] $REMOTE 已存在同名 tag $TAG 且指向不同提交，跳过（不覆盖）"
    fi
  done <<< "$LOCAL_TAGS"

  if [ "${#REFS[@]}" -eq 0 ]; then
    echo "[push-both] $REMOTE 无新增 tag"
    return 0
  fi

  echo "[push-both] 同步 ${#REFS[@]} 个新 tag 到 $REMOTE ..."
  git push "$REMOTE" "${REFS[@]}"
}

RESULTS=""
FAILED=0
for REMOTE in origin github; do
  URL="$(git remote get-url "$REMOTE" 2>/dev/null || true)"
  if [ -z "$URL" ]; then
    echo "[push-both] 跳过 $REMOTE：未配置 remote"
    RESULTS="$RESULTS $REMOTE=SKIP"
    continue
  fi

  if [ "$TAGS_ONLY" -ne 1 ]; then
    echo "[push-both] 推送到 $REMOTE ($URL) [$BRANCH] ..."
    if git push "$REMOTE" "HEAD:refs/heads/$BRANCH"; then
      RESULTS="$RESULTS $REMOTE(branch)=OK"
    else
      RESULTS="$RESULTS $REMOTE(branch)=FAILED"
      FAILED=1
    fi
  fi

  if sync_tags "$REMOTE"; then
    RESULTS="$RESULTS $REMOTE(tags)=OK"
  else
    RESULTS="$RESULTS $REMOTE(tags)=FAILED"
    FAILED=1
  fi
done

echo "[push-both] 结果:$RESULTS"
if [ "$FAILED" -ne 0 ]; then
  echo "[push-both] 存在推送失败的远端，请排查后重试" >&2
fi
exit "$FAILED"
