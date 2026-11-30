#!/usr/bin/env bash
# Remove what this lesson created: its containers (the lab names them all cf-...) and the stand-in agent
# image built by setup.sh. Safe to run more than once: -i ignores what is already gone.
podman rm -f -i -t 0 cf-agent cf-try >/dev/null
podman rmi -i localhost/cf-reader:1 >/dev/null
true
