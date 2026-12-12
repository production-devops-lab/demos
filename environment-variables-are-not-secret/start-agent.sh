#!/usr/bin/env bash
# Start the hardened log agent (lessons 1 to 3), with its key in an environment variable.
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro \
  -e ACME_LOG_KEY=demo-key-not-real \
  docker.io/fluent/fluent-bit:4.2.3
