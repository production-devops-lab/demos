#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 3): run /opt/agent/cat, the program WITH the file
# capability, with the fix flags (--cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt
# no-new-privileges). Does it read? Why?
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Expected answer (checked by the capture): NO, Permission denied. When a program WITH a file capability
# starts, the kernel uses the file's capabilities instead of the ones the process carried in (the ambient
# set the engine gave is dropped). The file asks for DAC_OVERRIDE, which --cap-drop ALL removed from the
# container's limit, and no-new-privileges would refuse it anyway. Result: no capability at all.
# Rule: one source of power. Give it from the engine, to a program without file capabilities.
set -uo pipefail
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro \
  localhost/cf-reader:1 /opt/agent/cat /var/log/acme-app/app.log
rc=$?
echo "exit code: $rc (not 0 = it could not read)"
[ "$rc" -ne 0 ]
