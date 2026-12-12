#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 4): start Alpine as cf-try with the secret as type=env
# (--secret acme_log_key,type=env,target=ACME_LOG_KEY) running `sleep 300`. Where is the key now: in
# podman inspect, in the environment, in /run/secrets?
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Expected answer (checked by the capture, read the output below the counts): type=env puts the key back in
# the environment (env count 1) and, on the Podman version of the lesson, in podman inspect too (count above 0),
# like the agent in the lesson. With type=mount (the default) both counts were 0 and the key was a file in
# /run/secrets. Prefer the file, when the tool can read its key from one; then prove it with the same counts.
# VERIFY AT CAPTURE: whether /run/secrets holds a file with type=env; write the answer from the output.
set -uo pipefail
podman rm -f -i -t 0 cf-try >/dev/null
podman run -d --name cf-try --secret acme_log_key,type=env,target=ACME_LOG_KEY \
  docker.io/library/alpine:3.20 sleep 300 >/dev/null
echo "lines with the key's value in podman inspect: $(podman inspect cf-try | grep -c demo-key-not-real)"
echo "lines with ACME_LOG_KEY in the environment: $(podman exec cf-try env | grep -c ACME_LOG_KEY)"
echo "the folder /run/secrets:"
podman exec cf-try ls -l /run/secrets 2>&1 || echo "(no such folder in this container)"
podman rm -f -t 0 cf-try >/dev/null
