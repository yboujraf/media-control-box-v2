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
