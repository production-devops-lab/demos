#!/usr/bin/env bash
# Remove what this lesson created: its containers (the lab names them all cf-...).
# Safe to run more than once: -i ignores the ones already gone.
podman rm -f -i -t 0 cf-agent cf-agent2 cf-try >/dev/null
