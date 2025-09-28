#!/usr/bin/env bash
# patch_00.sh — Repository skeleton (SoC-ready), idempotent & re-runnable
# Creates base folders, helper lib, minimal main scripts, env samples, and .gitignore
# Safe to run on an empty dir or an existing repo (won't clobber changed files).

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

# --- tiny helpers ---
ensure_dir(){ install -d -m 0755 "$1"; }
ensure_file(){ [[ -f "$1" ]] || install -D -m 0644 /dev/null "$1"; }
replace_if_changed(){ # replace atomically only if content differs
  local dst="$1" tmp; tmp="$(mktemp)"
  cat > "$tmp"
  if [[ ! -f "$dst" ]] || ! cmp -s "$tmp" "$dst"; then
    install -D -m 0644 "$tmp" "$dst"
    echo "updated:$dst"
  else
    echo "unchanged:$dst"
  fi
  rm -f "$tmp"
}

# --- 1) Base tree ---
ensure_dir "$ROOT/env"
ensure_dir "$ROOT/scripts/lib"
ensure_dir "$ROOT/scripts/main"
ensure_dir "$ROOT/scripts/proxy/templates"
ensure_dir "$ROOT/configs/prometheus/snippets"
ensure_dir "$ROOT/docs"
ensure_dir "$ROOT/var/logs"
ensure_dir "$ROOT/var/state"

# --- 2) .gitignore ---
replace_if_changed "$ROOT/.gitignore" <<'EOF'
# --- env & secrets ---
.env
*.local.env
env/*.local.env
secrets/
*.secret

# --- runtime artifacts ---
var/logs/
var/state/
var/data/
volumes/
**/*.log
*.pid
*.sock

# --- OS/editor ---
.DS_Store
Thumbs.db
*.swp
*.swo

# --- containers/dev ---
docker-compose.override.yml
EOF

# --- 3) env skeleton ---
replace_if_changed "$ROOT/env/global.env.example" <<'EOF'
# Global settings (example, no secrets)
SYS_ADMIN_EMAIL="you@example.com"
TZ="Europe/Brussels"
ORG_NAME="By-Research"

# Proxy mode — per-vhost renders live under scripts/proxy/<app>/
PROXY_PER_VHOST="true"
EOF

ensure_file "$ROOT/env/global.env"
ensure_file "$ROOT/env/global.local.env"  # ignored by .gitignore patterns

# --- 4) docs ---
replace_if_changed "$ROOT/docs/README.md" <<'EOF'
# Media Control Box — Clean Skeleton

This repository follows **separation of concerns** with small idempotent scripts:
- `scripts/lib/` — shared helpers
- `scripts/main/` — future orchestrator (plan/apply/status/remove)
- `scripts/proxy/` — proxy templates & per-vhost modules
- `configs/` — service configs (e.g., Prometheus)
- `env/*.env` — committed defaults (no secrets)
- `env/*.local.env` — secrets (ignored)

## Next patches (suggested order)
1. `patch_01_network.sh` — create `mcbox_net` + named volumes
2. `patch_02_prometheus.sh` — Prometheus container + base config
3. `patch_03_grafana.sh` — Grafana container + provisioning
4. `patch_04_turn.sh` — TURN (coturn) with Prometheus metrics
5. `patch_05_certbot.sh` — certbot (DNS-01 Cloudflare) + renewal helper
6. `patch_06_nginx.sh` — nginx proxy container + base files
7. `patch_07_proxy_grafana.sh` — per-vhost grafana + reload
8. `patch_08_main.sh` — stitch plan/apply/status/remove (orchestrator)

Each patch is **re-runnable** and prints clear actions in plan/status.
EOF

# --- 5) core helper lib ---
replace_if_changed "$ROOT/scripts/lib/core.sh" <<'EOF'
# shellcheck shell=bash
# Core helpers — source me from scripts. No set -e here (caller decides).

# logging
info(){ printf '[INFO] %s\n' "$*" >&2; }
warn(){ printf '[WARN] %s\n' "$*" >&2; }
err(){  printf '[ERR ] %s\n' "$*" >&2; exit 1; }

# fs helpers
ensure_dir(){ mkdir -p "$1"; }
write_if_changed(){ # write_if_changed <dst> (reads stdin)
  local dst="$1" tmp; tmp="$(mktemp)"
  cat > "$tmp"
  if [ ! -f "$dst" ] || ! cmp -s "$tmp" "$dst"; then
    mkdir -p "$(dirname "$dst")"
    mv "$tmp" "$dst"
    echo "updated:$dst"
  else
    rm -f "$tmp"
    echo "unchanged:$dst"
  fi
}

# env loader (committed defaults + local overrides)
env_load(){
  local name="$1" root="${2:-}"
  if [ -z "$root" ]; then
    # best-effort: infer repo root as three levels up from a typical script
    root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  fi
  [ -f "$root/env/${name}.env" ] && . "$root/env/${name}.env"
  [ -f "$root/env/${name}.local.env" ] && . "$root/env/${name}.local.env"
}

# require variables
require_vars(){
  local missing=0
  for v in "$@"; do
    if [ -z "${!v:-}" ]; then
      warn "missing var: $v"
      missing=1
    fi
  done
  [ "$missing" -eq 0 ] || err "required vars missing"
}

# docker helpers
docker_exists(){ docker ps -a --format '{{.Names}}' | grep -qx "$1"; }
docker_running(){ docker ps --format '{{.Names}}' | grep -qx "$1"; }

docker_reload_nginx(){
  # Reload nginx either as container 'nginx' or native service.
  if docker_running nginx; then
    docker exec nginx nginx -t >/dev/null && docker exec nginx nginx -s reload >/dev/null || true
    info "reloaded nginx container"
  elif command -v nginx >/dev/null 2>&1 && command -v systemctl >/dev/null 2>&1; then
    nginx -t && systemctl reload nginx || true
    info "reloaded system nginx"
  else
    warn "nginx not detected"
  fi
}
EOF

# --- 6) main scripts (placeholders) ---
replace_if_changed "$ROOT/scripts/main/plan.sh" <<'EOF'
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
EOF

replace_if_changed "$ROOT/scripts/main/apply.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

info "Nothing to apply in skeleton. Apply the numbered patches in order."
info "Try: ./patch_01_network.sh (once you add it)"
EOF

replace_if_changed "$ROOT/scripts/main/status.sh" <<'EOF'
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
EOF

replace_if_changed "$ROOT/scripts/main/remove.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd | sed 's|/scripts$||')"
. "$ROOT/scripts/lib/core.sh"

warn "Skeleton remove does nothing. Use future service remove scripts instead."
EOF

chmod +x "$ROOT/scripts/main/"*.sh || true

echo "DONE: skeleton ready. Next steps:"
echo "  1) git init && git add . && git commit -m 'patch_00 skeleton'"
echo "  2) Create and run numbered patches per concern"
