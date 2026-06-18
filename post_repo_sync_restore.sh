#!/usr/bin/env bash
# repo sync（--force-remove-dirty）完成后，恢复 rong 全部本地改动
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
BACKUP="$(cd "$(dirname "$0")" && pwd)"

echo "==> apply rong_changes_backup"
"$BACKUP/apply_after_repo_sync.sh"

for patch in bionic build__soong; do
  repo_path="${patch//__//}"
  [[ "$patch" == "build__soong" ]] && repo_path="build/soong"
  pf="$BACKUP/patches/${patch}.patch"
  [[ -f "$pf" && -s "$pf" ]] || continue
  echo "==> apply $pf -> $repo_path"
  (cd "$ROOT/$repo_path" && git apply --3way "$pf") || echo "WARN: manual merge $pf"
done

echo "==> done. verify:"
grep INFINITY_MAINTAINER "$ROOT/device/nubia/cerro/lineage_cerro.mk" || true
