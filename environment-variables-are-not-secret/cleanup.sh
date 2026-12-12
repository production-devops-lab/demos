#!/usr/bin/env bash
# Remove what this lesson created: its containers (the lab names them all cf-...) and the Podman secret.
# Safe to run more than once.
podman rm -f -i -t 0 cf-agent cf-try >/dev/null
podman secret rm acme_log_key >/dev/null 2>&1
true
