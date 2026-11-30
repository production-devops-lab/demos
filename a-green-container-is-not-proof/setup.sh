#!/usr/bin/env bash
# Lab of Production Case Files, case 1 (fictional app: acme-app). Rebuild it yourself:
#   bash setup.sh        (in this lesson's folder, as your NORMAL user: Podman runs rootless)
# logs/ plays the server's /var/log/acme-app. Inside a container it belongs to root (your user on the
# host becomes root in a rootless container), folder 0750 and file 0640, like on a real server.
# Needs: podman (Ubuntu: sudo apt install -y podman). Images: docker.io/fluent/fluent-bit:4.2.3,
# docker.io/library/alpine:3.20 (pulled when missing). state/ is where the agent keeps its bookmarks.
set -euo pipefail
mkdir -p logs
cat > logs/app.log <<'LOG'
2026-11-20T09:00:01Z INFO acme-app started on port 8080
2026-11-20T09:00:05Z INFO order 1001 paid
2026-11-20T09:00:09Z WARN order 1002 payment retry
2026-11-20T09:00:12Z INFO order 1002 paid
2026-11-20T09:00:20Z INFO order 1003 paid
LOG
chmod 0640 logs/app.log
chmod 0750 logs
mkdir -p state
podman unshare chown 1000:1000 state   # the agent runs as user 1000: give it its bookmark folder
echo "lab ready: logs/app.log, state/ (owned by the container's user 1000)"
