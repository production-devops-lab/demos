#!/usr/bin/env bash
# The same start, with the key from the Podman secret acme_log_key.
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro \
  --secret acme_log_key,type=env,target=ACME_LOG_KEY \
  docker.io/fluent/fluent-bit:4.2.3
