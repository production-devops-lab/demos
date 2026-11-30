#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 1): start a small Alpine container named cf-try that
# runs `sleep 300`, then ask it the lesson's three questions: which user, which powers, which filter.
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Answer: the same defaults as the agent. Alpine's image sets no user, so it runs as root (on the host:
# your own user, because Podman is rootless); it holds the engine's default capability list; the default
# seccomp profile is on ("filter"). The defaults come from the image and the engine, not from the app.
set -euo pipefail
podman rm -f -i -t 0 cf-try >/dev/null
podman run -d --name cf-try docker.io/library/alpine:3.20 sleep 300 >/dev/null
podman top cf-try user huser
podman top cf-try capeff
podman top cf-try seccomp
podman rm -f -t 0 cf-try >/dev/null
