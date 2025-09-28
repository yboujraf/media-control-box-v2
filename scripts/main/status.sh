#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

info "Skeleton status:"
echo " - Repo root: $ROOT"
echo " - Present dirs:"
for d in env scripts/lib scripts/main scripts/proxy/templates configs/prometheus/snippets var/logs var/state; do
  [ -d "$ROOT/$d" ] && echo "   * $d" || echo "   - $d (missing)"
done
