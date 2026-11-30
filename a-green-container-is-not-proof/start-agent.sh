#!/usr/bin/env bash
# Start the hardened log agent (lessons 1 to 5) with a config file: bash start-agent.sh [FILE]
conf=${1:-fluent-bit.conf}
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./state:/var/lib/fluent-bit \
  -v "./$conf:/fluent-bit/etc/fluent-bit.conf:ro" \
  docker.io/fluent/fluent-bit:4.2.3
