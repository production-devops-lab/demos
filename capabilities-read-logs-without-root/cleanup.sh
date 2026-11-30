#!/usr/bin/env bash
# Remove what this lesson created: its containers (the lab names them all cf-...), and the file the
# write test created in logs/ (it belongs to the container's user, so it is removed from inside
# Podman's user namespace). Safe to run more than once.
podman rm -f -i -t 0 cf-agent >/dev/null
[ -e logs/written-by-1000.txt ] && podman unshare rm -f logs/written-by-1000.txt
true
