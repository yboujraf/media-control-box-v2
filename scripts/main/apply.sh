#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

info "Nothing to apply in skeleton. Apply the numbered patches in order."
info "Try: ./patch_01_network.sh (once you add it)"
