#!/usr/bin/env bash
# Toggle INFINITY_STEALTH_MODE in stealth_config.mk (repo root as cwd).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../../.." && pwd)"
MK="${ROOT}/device/nubia/cerro/stealth/stealth_config.mk"

if [ ! -f "$MK" ]; then
    echo "error: not found: $MK" >&2
    exit 1
fi

if grep -q '^INFINITY_STEALTH_MODE := true' "$MK"; then
    sed -i 's/^INFINITY_STEALTH_MODE := true/INFINITY_STEALTH_MODE := false/' "$MK"
    echo "INFINITY_STEALTH_MODE=false (normal / dev-friendly build)"
else
    sed -i 's/^INFINITY_STEALTH_MODE := false/INFINITY_STEALTH_MODE := true/' "$MK"
    echo "INFINITY_STEALTH_MODE=true (stealth build — see stealth/README_CN.md)"
fi

grep '^INFINITY_STEALTH_MODE' "$MK"
