#!/usr/bin/env bash
# Remove what this lesson created: its containers (the lab names them all cf-...) and state/, whose files
# belong to the container's user (so they are removed from inside Podman's user namespace).
# Safe to run more than once.
podman rm -f -i -t 0 cf-agent cf-try >/dev/null
[ -d state ] && podman unshare rm -rf state
true
