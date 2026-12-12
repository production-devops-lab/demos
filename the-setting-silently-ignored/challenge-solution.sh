#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 5): in the broken config (DB under [SERVICE]), delete
# `Read_from_Head On`, then restart. Duplicates? What do you lose instead?
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Expected answer (checked by the capture): no duplicates, but you LOSE lines. Without a bookmark and
# without Read_from_Head, the agent starts at the END of each file: the lines already there are never sent,
# and the lines written while it is stopped are skipped at the next start. The real fix is still the DB
# line inside the tail input: it is what lets an agent resume exactly where it stopped.
set -uo pipefail
count() { podman logs cf-try 2>&1 | grep -c order; }
cat > nohead.conf <<'CONF'
[SERVICE]
    Flush  1
    DB     /var/lib/fluent-bit/acme-tail.db
[INPUT]
    Name   tail
    Path   /var/log/acme-app/*.log
[OUTPUT]
    Name    stdout
    Match   *
    Format  json_lines
CONF
podman rm -f -i -t 0 cf-agent cf-try >/dev/null
podman run -d --name cf-try --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro \
  -v ./nohead.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3 >/dev/null
sleep 4
echo "after the first start (4 orders already in the log): $(count) sent"
echo "2026-11-20T09:01:00Z INFO order 1004 paid" >> logs/app.log
sleep 3
echo "after a new order while running: $(count) sent"
podman stop -t 5 cf-try >/dev/null
echo "2026-11-20T09:02:00Z INFO order 1005 paid" >> logs/app.log
podman start cf-try >/dev/null
sleep 4
echo "after a restart, with order 1005 written while stopped: $(count) sent (1005: $(podman logs cf-try 2>&1 | grep -c 'order 1005'))"
podman rm -f -t 0 cf-try >/dev/null
