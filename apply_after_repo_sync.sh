#!/usr/bin/env bash
# repo sync 后恢复 rong 的本地改动
set -euo pipefail

BACKUP="$(cd "$(dirname "$0")" && pwd)"
if [[ -n "${1:-}" ]]; then
  ROOT="$(cd "$1" && pwd)"
elif [[ -n "${INFINITYX_SRC:-}" ]]; then
  ROOT="$(cd "$INFINITYX_SRC" && pwd)"
else
  ROOT="$(cd "$BACKUP/../.." && pwd)"
fi
PATCH_DIR="$BACKUP/patches"
FILES_DIR="$BACKUP/files"

apply_patch() {
  local repo="$1"
  local patch="$2"
  local src="$ROOT/$repo"
  [[ -f "$patch" ]] || return 0
  [[ -s "$patch" ]] || return 0
  [[ -d "$src/.git" ]] || { echo "WARN: no git $repo"; return 0; }
  echo "==> patch $repo"
  (cd "$src" && git apply --3way "$patch") || {
    echo "WARN: git apply failed for $repo — 请手动合并 patches/$(basename "$patch")"
    return 0
  }
}

copy_untracked() {
  local repo="$1"
  local from="$FILES_DIR/$repo"
  [[ -d "$from" ]] || return 0
  echo "==> copy new files $repo"
  (cd "$from" && find . -type f -print0) | while IFS= read -r -d '' rel; do
    rel="${rel#./}"
    install -D "$from/$rel" "$ROOT/$repo/$rel"
  done
}

for patch in "$PATCH_DIR"/*.patch; do
  [[ -f "$patch" ]] || continue
  base="$(basename "$patch" .patch)"
  repo="${base//__//}"
  apply_patch "$repo" "$patch"
done

for repo_dir in "$FILES_DIR"/*; do
  [[ -d "$repo_dir" ]] || continue
  repo="${repo_dir#$FILES_DIR/}"
  copy_untracked "$repo"
done

echo
echo "恢复完成。请检查："
echo "  grep INFINITY_MAINTAINER $ROOT/device/nubia/cerro/lineage_cerro.mk"
echo "  test -f $ROOT/packages/apps/NubiaParts/config.mk"
echo "  test -f $ROOT/device/nubia/cerro/stealth/stealth.mk"
echo "  test -f $ROOT/AGC8.7.250.apk || echo '缺少根目录 AGC apk'"
echo
echo "然后: cd $ROOT && source build/envsetup.sh && breakfast cerro"
