# The no-new-privileges Trap: When Hardening Breaks Your Agent

![The no-new-privileges Trap: When Hardening Breaks Your Agent](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

You add one hardening flag, no-new-privileges, and a log agent that worked yesterday gets Permission denied. Nothing in its config changed. We reproduce it with an image whose program carries a file capability, read that capability with getcap, and draw what the kernel does when the program starts: with no-new-privileges a file capability is a gain, and gains are refused. Then the trap inside the trap (testing from root says everything is fine), and the fix that keeps the flag on: give the capability from the engine, to a program without file capabilities. Rootless Podman, real outputs. The lab, the challenge and its solution are in the demos repo.

## Files in this folder

- [`fluent-bit.conf`](fluent-bit.conf)
- [`reader/Containerfile`](reader/Containerfile)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)
- [`cleanup.sh`](cleanup.sh)
- [`setup.sh`](setup.sh)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

The outputs below were captured for real on the lab cluster. On yours, names, ages, IPs and ports will differ; everything else should match.

## The lesson, step by step

The same explanations as the video, with every command and its real output. Read it, then run it yourself.

We added one hardening flag, and a log agent that worked yesterday gets permission denied. Nothing in its config changed. Today: why, how to spot it, and the fix that keeps the flag.

You will need lessons one and two of this case: capabilities, and cap add. And users and file permissions, from Linux from Zero. To follow along: Podman, as a normal user. Or just watch.

### The plan

First, an agent that works, as a normal user. We add no new privileges, and it breaks. Why: a power stored on the file. And the fix that keeps the flag on.

### It works

- `file capability — A capability stored on a program file, granted when it starts (like a badge sewn into a uniform: whoever wears it gets in)`: 
New word: file capability. A capability stored on the program file, granted when the program starts. A badge sewn into the uniform.

```
FROM docker.io/library/alpine:3.20
RUN apk add --no-cache libcap-setcap libcap-getcap \
 && mkdir -p /opt/agent \
 && cp /bin/busybox /opt/agent/cat \
 && setcap cap_dac_override+ep /opt/agent/cat
USER 1000:1000
CMD ["/opt/agent/cat", "/var/log/acme-app/app.log"]
```

Some agent images work like this one, our small stand-in. Alpine, plus the tools for file capabilities. Its agent program is a copy of cat, the file reader, in slash opt slash agent. Set cap sews a badge onto that file: DAC override, from lesson two. It runs as user one thousand, and by default reads our log.

```console
$ podman run --rm -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1
```

We run it with one mount, nothing else.

- `podman run --rm`: start, delete when done
Podman run, dash dash r m: start it, delete it when it ends.

- `-v ./logs:/var/log/acme-app:ro`: the logs, read-only
Our logs folder, read-only, as before.

- `localhost/cf-reader:1`: our stand-in, built locally
Our stand-in image, built on this machine. Localhost means it comes from no registry.

Does it read the log, as user one thousand?

```console
$ podman run --rm -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1
2026-11-20T09:00:01Z INFO acme-app started on port 8080
2026-11-20T09:00:05Z INFO order 1001 paid
2026-11-20T09:00:09Z WARN order 1002 payment retry
2026-11-20T09:00:12Z INFO order 1002 paid
2026-11-20T09:00:20Z INFO order 1003 paid
```

Five lines. It works, as a normal user, with no extra flags. Thanks to the badge on the file. Let's see the badge. Getcap prints the capabilities stored on a file.

```console
$ podman run --rm localhost/cf-reader:1 getcap /opt/agent/cat
/opt/agent/cat cap_dac_override=ep
```

DAC override, equals e p: effective and permitted. Granted every time the program starts.

### The hardening

- `no-new-privileges — A process flag: nothing started from here may gain new powers (like a one-way door: you may hand badges back, never pick new ones up)`: 
Now the hardening flag: no new privileges. Nothing started from this process may gain new powers. A one-way door: badges go back, never in.

A security review asks for it everywhere. Same command, plus dash dash security opt, no new privileges.

```console
$ podman run --rm --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1
cat: can't open '/var/log/acme-app/app.log': Permission denied
```

Permission denied. Same image, same files, same user. One flag.

### Why

**What the kernel does when the program starts**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 520}}}%%
flowchart LR
  P["user 1000<br/><b>no capabilities</b>"] -->|"starts /opt/agent/cat"| F["the file says:<br/><b>+ DAC_OVERRIDE</b>"]
  F -->|"no flag"| Y["granted: <b>reads</b>"]
  F -->|"no-new-privileges"| N["a gain: <b>refused</b><br/>Permission denied"]
  classDef ask fill:#21262d,stroke:#8b949e,color:#ffffff
  classDef ok fill:#1f6f43,stroke:#3fb950,color:#ffffff
  classDef no fill:#5a1e1e,stroke:#f85149,color:#ffffff
  class P,F ask
  class Y ok
  class N no
```

User one thousand starts with no capabilities, and the file asks for DAC override: a gain. Without the flag, it is granted. With no new privileges, it is refused.

How to notice? It breaks right after a hardening change, with no config change. Permission denied, on files it read yesterday. Then check the program with getcap. A file capability is the suspect.

### So far

So far: a file capability lets a normal user's program read. No new privileges refuses it. Next: a test that lies, then the fix. If this is helping, subscribe: the next lesson finds a secret that is not secret.

### A test that lies

A trap inside the trap. A quick test from root, with set priv, says everything works. Why? Started from root, the test still holds root's powers. Nothing is gained, so nothing is refused. Test as the real user: in the container, or with su ops.

### The fix

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1 cat /var/log/acme-app/app.log
```

The fix keeps the flag on. The power comes from the engine, before the program starts.

- `--cap-drop ALL --cap-add DAC_READ_SEARCH`: one power, from the engine
From lesson two: drop everything, add DAC read search. The process holds it before it starts.

- `--security-opt no-new-privileges`: the hardening stays on
No new privileges stays on.

- `cat /var/log/acme-app/app.log`: plain cat: no file capability
And plain cat, a program with no badge on the file.

Does it read now, with the hardening on?

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1 cat /var/log/acme-app/app.log
2026-11-20T09:00:01Z INFO acme-app started on port 8080
2026-11-20T09:00:05Z INFO order 1001 paid
2026-11-20T09:00:09Z WARN order 1002 payment retry
2026-11-20T09:00:12Z INFO order 1002 paid
2026-11-20T09:00:20Z INFO order 1003 paid
```

The five lines. The power was held before the start, so nothing was gained. Nothing to refuse.

Now the real agent, started as in lesson two. And our delivery check. Four means everything arrived.

Fluent Bit: user one thousand, one capability, and no new privileges.

```console
$ podman run -d --name cf-agent --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
2a4bf729a49bbcdae25650deddf3faae28f8f9b516134f57db299c0e2c6130cd
```

And the delivery check.

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Four. Hardened, and still shipping every line.

### Recap

Recap. A file capability is a gain at start. No new privileges refuses it. Spot it: it breaks after hardening, and getcap shows a capability on the file. Test as the real user, never from root. Your challenge: run the program with the badge, with the fix flags. Does it read, and why? The answer is in the demo repo.

### Where next

Next: a key we passed to the agent, that anyone could read. Subscribe, and that lesson finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
podman run --rm -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1
podman run --rm localhost/cf-reader:1 getcap /opt/agent/cat
podman run --rm --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro localhost/cf-reader:1 cat /var/log/acme-app/app.log
podman run -d --name cf-agent --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH --security-opt no-new-privileges -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
podman logs cf-agent 2>&1 | grep -c order
```

## Challenge

Your challenge: run the program with the badge, with the fix flags. Does it read, and why? The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
