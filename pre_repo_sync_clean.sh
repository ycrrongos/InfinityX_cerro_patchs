#!/usr/bin/env bash
# repo sync 前：清锁、丢弃已备份的本地改动、修复 hooks 冲突仓
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

echo "==> remove stale lock files"
find .repo -name '*.lock' -type f -delete 2>/dev/null || true

RESET_REPOS=(
  bionic build/soong
  device/nubia/cerro device/nubia/sm8650-common
  frameworks/base
  packages/apps/GameSpace packages/apps/NubiaParts packages/apps/InfinitySuite
  packages/apps/Settings packages/apps/Launcher3 packages/apps/LineageParts
  system/security lineage-sdk packages/modules/adb
  device/lineage/sepolicy vendor/infinity vendor/extras
)

for repo in "${RESET_REPOS[@]}"; do
  [[ -d "$repo/.git" ]] || continue
  echo "==> reset $repo"
  (cd "$repo" && git reset --hard HEAD && git clean -fd)
done

HOOKS_FIX_REPOS=(
  packages/apps/CertInstaller
  packages/apps/KeyChain
  packages/apps/ThemePicker
  packages/modules/Permission
  vendor/google/gms
)

for repo in "${HOOKS_FIX_REPOS[@]}"; do
  echo "==> hooks-fix $repo"
  rm -rf "$repo" ".repo/projects/${repo}.git"
done

echo "==> pre_repo_sync_clean done"
