# The Setting That Was Silently Ignored: Fluent Bit's Tail DB

![The Setting That Was Silently Ignored: Fluent Bit's Tail DB](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

After every restart of the log agent, every log line arrived twice, and the config already had the line meant to stop it. We reproduce it with Fluent Bit: the tail position database, DB, written in the service section instead of the input. No error, and no warning about it. We count the duplicates after a restart, read the agent's warnings, prove the setting never did anything (its file was never created), move it into the tail input, and prove the fix the same way: the count holds, and the database file appears with SQLite's -shm and -wal files. The rule for every config change: prove the setting has an effect. Rootless Podman, real outputs. The lab, the challenge and its solution are in the demos repo.

## Files in this folder

- [`fluent-bit-fixed.conf`](fluent-bit-fixed.conf)
- [`fluent-bit.conf`](fluent-bit.conf)
- [`start-agent.sh`](start-agent.sh)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)
- [`cleanup.sh`](cleanup.sh)
- [`setup.sh`](setup.sh)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

The outputs below were captured for real on the lab cluster. On yours, names, ages, IPs and ports will differ; everything else should match.

## The lesson, step by step

The same explanations as the video, with every command and its real output. Read it, then run it yourself.

We added one line to the agent's config, to keep its place in the logs. The agent said not a word about it. After a restart, every log line arrived twice.

You will need lessons one to four of this case. And reading config files, from Linux from Zero. To follow along: Podman, as a normal user. Or just watch.

### The plan

First, the setting, and what it should do. Then we restart, and count the duplicates. We prove the setting did nothing. Then we move it to the right place, and prove that too.

### The setting

- `position database — A small file where the agent writes how far it has read (like a bookmark in every log file)`: 
New word: position database. A small file where the agent writes how far it has read each log. A bookmark in every book.

```
[SERVICE]
    Flush  1
    DB     /var/lib/fluent-bit/acme-tail.db
[INPUT]
    Name            tail
    Path            /var/log/acme-app/*.log
    Read_from_Head  On
[OUTPUT]
    Name    stdout
    Match   *
    Format  json_lines
```

The service section: settings for the agent as a whole. The added line: D B, the bookmark file, in a folder that survives the container. The tail input. Read from head: for a file with no bookmark, start at the top. And the output: one JSON line per record, as in lesson one.

Our tools today. The start script, with the hardened start from lesson four. Our delivery check. Four means every order, once. And podman restart: stop the agent, and start it again.

```
#!/usr/bin/env bash
# Start the hardened log agent (lessons 1 to 4) with a config file: bash start-agent.sh [FILE]
conf=${1:-fluent-bit.conf}
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./state:/var/lib/fluent-bit \
  -v "./$conf:/fluent-bit/etc/fluent-bit.conf:ro" \
  docker.io/fluent/fluent-bit:4.2.3
```

Change one: the config file to use. The first argument, or fluent bit dot conf when there is none. The hardened start, as in lesson four. Change two: a state folder, where the bookmark file should go. The lab gave it to user one thousand. And the chosen config file, read-only.

### Twice

We start the agent with the config we just read.

```console
$ bash start-agent.sh
42c8080b8575f9a3185e3929b1e10ae3731591098aa10b7046ff47085600b506
```

How many records did it send?

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Four. So far, so good.

Now a restart: an update, a reboot, a crash. It happens every week.

```console
$ podman restart cf-agent
cf-agent
```

Nothing new was written to the log. How many records now?

```console
$ podman logs cf-agent 2>&1 | grep -c order
8
```

Eight. The same four orders, sent twice. Downstream, that is double counts and double alerts.

Why twice? At start, the agent looks for each file's bookmark. No bookmark, so read from head: from the top, again. So the bookmark was never written. Let's prove it.

### So far

So far: a D B line in the config, and no error. After a restart, every record arrives twice. Next: prove what the setting really did. Then the fix. If this is helping, subscribe: the next lesson shows a green container that lies.

### Prove it

If the setting worked, its bookmark file is in the state folder. Ls lists it.

```console
$ ls state
```

Nothing. The bookmark file was never created. The setting did nothing at all. Did the agent warn us? Grep dash i finds warn, in upper or lower case.

```console
$ podman logs cf-agent 2>&1 | grep -i warn
{"date":1796982103.291307,"log":"2026-11-20T09:00:09Z WARN order 1002 payment retry"}
[2026/12/11 09:41:54.458503873] [ warn] [engine] service will shutdown in max 5 seconds
{"date":1796982115.184826,"log":"2026-11-20T09:00:09Z WARN order 1002 payment retry"}
```

A few lines. Two are our own log record, the order payment retry, sent twice. Read the rest: not one line names D B. The agent accepted the setting, and ignored it.

Why? D B is a setting of the tail input. Each input keeps its own bookmarks. The service section did not reject a key it does not know. A setting in the wrong place is no setting at all.

### The fix

```
[SERVICE]
    Flush  1
[INPUT]
    Name            tail
    Path            /var/log/acme-app/*.log
    Read_from_Head  On
    DB              /var/lib/fluent-bit/acme-tail.db
[OUTPUT]
    Name    stdout
    Match   *
    Format  json_lines
```

The same file, with one line moved. D B now sits inside the tail input, with its other settings.

Podman r m dash f deletes the old agent, from lesson four. The script starts a new one, with the fixed config.

Out with the old agent.

```console
$ podman rm -f cf-agent
cf-agent
```

In with the new one, and the fixed config.

```console
$ bash start-agent.sh fluent-bit-fixed.conf
1ca8698e7c00a9207bbad8acd0ca6ccb916670252035043aee603efdad9412df
```

A new container: its log starts empty. How many records?

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Four, once each.

The same restart as before.

```console
$ podman restart cf-agent
cf-agent
```

And the count.

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Still four. No duplicates. And the bookmark file?

```console
$ ls state
acme-tail.db
acme-tail.db-shm
acme-tail.db-wal
```

There it is: acme tail dot d b. The two files next to it, dash s h m and dash w a l, are SQLite's helper files. The setting now has an effect we can see.

Rules. One D B file per input. Never share a bookmark file. Keep it on a folder that survives the container. No error does not mean working. Prove the effect: the file it creates, the behaviour it changes.

### Recap

Recap. D B in the service section: accepted, ignored, and duplicates after a restart. D B in the tail input: bookmarks written, no duplicates. Prove a setting by its effect: a file, a count. Your challenge: delete read from head in the broken config, and restart. Duplicates, or something lost? The answer is in the demo repo.

### Where next

Next: an edit that did nothing, and a container that looked green. Subscribe, and that lesson finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
bash start-agent.sh
podman logs cf-agent 2>&1 | grep -c order
podman restart cf-agent
ls state
podman logs cf-agent 2>&1 | grep -i warn
podman rm -f cf-agent
bash start-agent.sh fluent-bit-fixed.conf
```

## Challenge

Your challenge: delete read from head in the broken config, and restart. Duplicates, or something lost? The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
