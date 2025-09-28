#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

info "Plan (skeleton):"
echo " - Ensure base network/volumes (future patch_01_network.sh)"
echo " - Bring up Prometheus (future patch_02_prometheus.sh)"
echo " - Bring up Grafana (future patch_03_grafana.sh)"
echo " - Bring up TURN (future patch_04_turn.sh)"
echo " - Obtain certs (future patch_05_certbot.sh)"
echo " - Start nginx proxy (future patch_06_nginx.sh)"
echo " - Apply grafana vhost (future patch_07_proxy_grafana.sh)"
