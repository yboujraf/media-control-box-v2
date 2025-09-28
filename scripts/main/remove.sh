#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

warn "Skeleton remove does nothing. Use future service remove scripts instead."
