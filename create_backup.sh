#!/usr/bin/env bash
# 生成 rong 对 InfinityX cerro 的本地改动备份（repo sync 前执行）
set -euo pipefail

BACKUP="$(cd "$(dirname "$0")" && pwd)"
if [[ -n "${1:-}" ]]; then
  ROOT="$(cd "$1" && pwd)"
elif [[ -n "${INFINITYX_SRC:-}" ]]; then
  ROOT="$(cd "$INFINITYX_SRC" && pwd)"
else
  ROOT="$(cd "$BACKUP/../.." && pwd)"
fi
STAMP="$(date +%Y%m%d_%H%M%S)"
PATCH_DIR="$BACKUP/patches"
FILES_DIR="$BACKUP/files"
META="$BACKUP/MANIFEST_${STAMP}.txt"

mkdir -p "$PATCH_DIR" "$FILES_DIR"

REPOS=(
  bionic
  build/soong
  device/nubia/cerro
  device/nubia/sm8650-common
  frameworks/base
  packages/apps/GameSpace
  packages/apps/NubiaParts
  packages/apps/InfinitySuite
  packages/apps/Settings
  packages/apps/Launcher3
  packages/apps/LineageParts
  system/security
  lineage-sdk
  packages/modules/adb
  device/lineage/sepolicy
  vendor/infinity
)

{
  echo "# rong InfinityX cerro 改动备份"
  echo "# 生成时间: $(date -Iseconds)"
  echo "# 源码根: $ROOT"
  echo
} > "$META"

for repo in "${REPOS[@]}"; do
  safe="${repo//\//__}"
  src="$ROOT/$repo"
  [[ -d "$src/.git" ]] || { echo "SKIP (no git): $repo" | tee -a "$META"; continue; }

  if ! (cd "$src" && git diff --quiet && git diff --cached --quiet && [[ -z "$(git ls-files --others --exclude-standard)" ]]); then
    (cd "$src" && git diff; git diff --cached) > "$PATCH_DIR/${safe}.patch" || true
    (cd "$src" && git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
      case "$f" in
        *.apk) echo "SKIP large/untracked apk: $repo/$f" >> "$META"; continue ;;
      esac
      install -D "$f" "$FILES_DIR/$repo/$f"
    done)
    {
      echo "## $repo"
      echo "patch: patches/${safe}.patch"
      (cd "$src" && git status -s -uall)
      echo
    } >> "$META"
    echo "OK $repo"
  else
    echo "CLEAN $repo" >> "$META"
  fi
done

# 根目录 AGC（device 里多为占位/链接，真包在树根）
if [[ -f "$ROOT/AGC8.7.250.apk" ]]; then
  echo "## 根目录 AGC8.7.250.apk（233MB，未复制进 files/，请自行保留）" >> "$META"
fi

ln -sfn "MANIFEST_${STAMP}.txt" "$BACKUP/MANIFEST_LATEST.txt"
echo "Done -> $BACKUP"
