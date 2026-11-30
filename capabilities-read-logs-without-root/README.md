# Linux Capabilities, Simply: Read Every Log Without Being Root

![Linux Capabilities, Simply: Read Every Log Without Being Root](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

A log agent that is not root hits Permission denied on /var/log, so people give it root back. There is a smaller key. We read the folder's permission bits, see why root walks through them, and compare the two capabilities that open the lock: CAP_DAC_OVERRIDE reads and writes anything, CAP_DAC_READ_SEARCH only reads and lists. Then we drop every capability, add back the one we need, prove that reading works and writing does not, and run Fluent Bit as user 1000 with one single capability. Rootless Podman, real outputs. The lab, the challenge and its solution are in the demos repo.

## Files in this folder

- [`fluent-bit.conf`](fluent-bit.conf)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)
- [`cleanup.sh`](cleanup.sh)
- [`setup.sh`](setup.sh)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

The outputs below were captured for real on the lab cluster. On yours, names, ages, IPs and ports will differ; everything else should match.

## The lesson, step by step

The same explanations as the video, with every command and its real output. Read it, then run it yourself.

Last time, our agent stopped being root, and went blind. Today it reads every log again, without root, with one single power. And we prove it can write nothing.

You will need lesson one of this case. And file permissions: owner, group, other. Linux from Zero teaches them. To follow along: Podman, as a normal user. Or just watch.

### The plan

First, we hit the wall: permission denied. Then, why root walks through it. Two capabilities that open it, and their difference. Then the agent, with one capability, proven.

### The wall

```console
$ podman run --rm --user 1000:1000 -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 ls /var/log/acme-app
```

We do not need the agent to test reading. A tiny throwaway container will do.

- `podman run --rm`: start, delete when done
Podman run starts it. Dash dash r m deletes it when it ends.

- `--user 1000:1000`: a normal user
Dash dash user one thousand: a normal user, like the agent in lesson one.

- `-v ./logs:/var/log/acme-app:ro`: the logs, read-only
The same logs folder, read-only.

- `docker.io/library/alpine:3.20`: a tiny Linux image
Alpine: a tiny Linux image.

- `ls /var/log/acme-app`: the command inside: list
And the command it runs inside: list the logs folder.

Can user one thousand list the logs folder?

```console
$ podman run --rm --user 1000:1000 -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 ls /var/log/acme-app
ls: can't open '/var/log/acme-app': Permission denied
```

Permission denied. The same wall our agent hit in lesson one. Who owns the folder? The same command without dash dash user, so as root, with ls dash l d n.

```console
$ podman run --rm -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 ls -ldn /var/log/acme-app
drwxr-x---    2 0        0             4096 Nov 27 11:27 /var/log/acme-app
```

Owner zero, root: read, write, enter. Group zero: read and enter. Everybody else: nothing. User one thousand is everybody else. So: denied.

### Why root walks through

- `DAC — The owner, group and other permission bits on every file (like the lock on each door, set by the owner)`: 
Those bits have a name: D A C, discretionary access control. The lock on each door, set by its owner.

**How the kernel checks a read**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 520}}}%%
flowchart LR
  R["a process asks:<br/><b>read this file</b>"] --> K{"holds a capability<br/>that skips the lock?"}
  K -->|"yes"| OK["<b>allowed</b>"]
  K -->|"no"| B{"owner, group<br/>or other bits allow it?"}
  B -->|"yes"| OK
  B -->|"no"| NO["<b>Permission denied</b>"]
  classDef ask fill:#21262d,stroke:#8b949e,color:#ffffff
  classDef ok fill:#1f6f43,stroke:#3fb950,color:#ffffff
  classDef no fill:#5a1e1e,stroke:#f85149,color:#ffffff
  class R,K,B ask
  class OK ok
  class NO no
```

Before the lock, the kernel asks one question: does this process hold a capability that skips it? Root holds them. That is why root walks through.

Two capabilities skip it. DAC override: read, write and enter anything. DAC read search: read files and list folders. Nothing else. Our agent only reads. The second one is enough.

- `least privilege — Give a program only the powers its job needs (like a key to the mail room, not the master key)`: 
That is least privilege: only the powers the job needs. A key to the mail room, not the master key.

### One key

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 cat /var/log/acme-app/app.log
```

Same test reader, two new flags.

- `--cap-drop ALL`: start from zero powers
Dash dash cap drop all: start from zero capabilities.

- `--cap-add DAC_READ_SEARCH`: add back one: read and list
Dash dash cap add: give back one, DAC read search.

- `cat /var/log/acme-app/app.log`: read the log
And inside, cat reads the log file.

Can user one thousand read the log now?

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 cat /var/log/acme-app/app.log
2026-11-20T09:00:01Z INFO acme-app started on port 8080
2026-11-20T09:00:05Z INFO order 1001 paid
2026-11-20T09:00:09Z WARN order 1002 payment retry
2026-11-20T09:00:12Z INFO order 1002 paid
2026-11-20T09:00:20Z INFO order 1003 paid
```

The five lines of the log. User one thousand reads them, with a single capability.

### So far

So far: user one thousand hits the folder's lock. DAC read search skips it, for reading. Next: can it write? Then the real agent. If this is helping, subscribe: the next lesson shows a hardening flag that breaks an agent.

### Writing: no

Now, can it write? This time the folder is shared without colon r o, so only the capability decides.

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app docker.io/library/alpine:3.20 touch /var/log/acme-app/written-by-1000.txt
touch: /var/log/acme-app/written-by-1000.txt: Permission denied
```

Permission denied. Read search reads and lists. Nothing more. The same test with DAC override instead.

```console
$ podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_OVERRIDE -v ./logs:/var/log/acme-app docker.io/library/alpine:3.20 touch /var/log/acme-app/written-by-1000.txt
```

No error: the file was written. Override would let the agent change, or delete, the logs it ships.

Side by side. DAC override: read, list, and write. DAC read search: read and list, no write. For a log agent, read search is the smaller key.

### The agent

Now the real agent. From lesson one: podman run dash d, with a name. Podman top: who runs it, with which powers. And our delivery check. Four means everything arrived.

The agent, as user one thousand, with only DAC read search.

```console
$ podman run -d --name cf-agent --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
7de635e52b85bffa8773cb19f7143433fc6fc998062d9166542179659d6c6ce5
```

Who runs it, with which powers?

```console
$ podman top cf-agent user capeff
USER        EFFECTIVE CAPS
ops    DAC_READ_SEARCH
```

User ops, our one thousand. One capability: DAC read search. Nothing else. And the delivery check.

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Four. Every order arrived. Not root, one key, and the job is done.

Good to know. Today the engine gave the capability to the process, with cap add. A capability can also live on the program file. That is a file capability. Next lesson shows when a file capability silently fails.

### Recap

Recap. Root skips file permissions through capabilities. Cap drop all, then cap add DAC read search: read and list, no write. Always prove both sides: what works, and what is denied. Your challenge: as user one thousand, with only read search, try to delete the log, with a writable mount. What happens, and why? The answer is in the demo repo.

### Where next

Next: the hardening flag that silently takes a power away. Subscribe, and that lesson finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
podman run --rm --user 1000:1000 -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 ls /var/log/acme-app
podman run --rm -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 ls -ldn /var/log/acme-app
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app:ro docker.io/library/alpine:3.20 cat /var/log/acme-app/app.log
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app docker.io/library/alpine:3.20 touch /var/log/acme-app/written-by-1000.txt
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_OVERRIDE -v ./logs:/var/log/acme-app docker.io/library/alpine:3.20 touch /var/log/acme-app/written-by-1000.txt
podman run -d --name cf-agent --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
podman top cf-agent user capeff
podman logs cf-agent 2>&1 | grep -c order
```

## Challenge

Your challenge: as user one thousand, with only read search, try to delete the log, with a writable mount. What happens, and why? The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
