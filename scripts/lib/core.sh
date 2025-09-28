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
