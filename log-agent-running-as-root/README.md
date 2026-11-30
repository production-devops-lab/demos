# Why Is My Log Agent Running as Root? (Production Case Files)

![Why Is My Log Agent Running as Root? (Production Case Files)](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Your log agent ships every line and nobody complains, but it runs as root with eleven capabilities it never uses. In this first Production Case File we start Fluent Bit in a container the way the example says, then ask three questions with podman top: which user, which capabilities, which seccomp filter. We find where each default comes from (the image, the engine, your own command), then take root away with one flag and watch the agent go blind: the problem the next lesson solves. Rootless Podman, a fictional app, real outputs. The lab, the challenge and its solution are in the demos repo.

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

Our log agent ships every line, and nobody complains. But it runs as root, with powers it never uses. In six minutes: how to see it, and where it comes from.

You will need users and permissions, from Linux from Zero. And containers and images, from Containers from Zero. To follow along: Podman, as a normal user. Or just watch.

### The plan

Case one of Production Case Files. We start the agent the way the example says. Three questions: which user, which powers, which filter. Where each default comes from. Then we take root away, and something breaks.

- `log agent — A program that reads log files and sends them on (like a postman who empties every mailbox on the street)`: 
First, a word. A log agent is a program that reads log files and sends them on. Think of a postman who empties every mailbox.

### The setup

```
[SERVICE]
    Flush  1
[INPUT]
    Name            tail
    Path            /var/log/acme-app/*.log
    Read_from_Head  On
[OUTPUT]
    Name    stdout
    Match   *
    Format  json_lines
```

Our agent is Fluent Bit, open source. The service section: send every second. The input, tail, reads every log file of our app, acme app, from the top. The output, for this lab: print each record as one JSON line.

```console
$ podman run -d --name cf-agent -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
```

The start command, copied from an example.

- `podman run`: start a new container
Podman run starts a new container.

- `-d`: in the background
Dash d: in the background.

- `--name cf-agent`: a name we choose
Dash dash name: cf agent, a name we choose.

- `-v ./logs:/var/log/acme-app:ro`: the logs, read-only
Dash v shares our logs folder as slash var slash log slash acme app. Colon r o: read-only.

- `-v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro`: our config file, read-only
A second dash v shares our config file.

- `docker.io/fluent/fluent-bit:4.2.3`: official image, exact version
The official image, exact version. Nothing here says which user, or which powers.

One check for the whole case. Podman logs shows what the agent printed. Two, greater than, ampersand, one, joins both output streams. Grep dash c counts the lines with the word order. Our log has four orders. Four means everything arrived.

### It works

We start the agent exactly as the example says.

```console
$ podman run -d --name cf-agent -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
115dd273cb5ad8f62867a75ffd02f18ed59b079bb6d9ee7b3e931be0c493690e
```

Did the logs arrive? Our check counts the records it printed.

```console
$ podman logs cf-agent 2>&1 | grep -c order
4
```

Four. Everything arrived, and nobody looks further. We will.

### Which user?

Which user runs the agent? Podman top lists the processes of one container, with the columns we ask for.

```console
$ podman top cf-agent user huser
USER        HUSER
root        1000
```

User, inside the container: root. Nobody asked for root. It is a default. H user is the user on the host: one thousand, our own user, by number. Podman runs rootless.

- `rootless — Containers started by a normal user, with no root on the host (like the boss of your own flat, not of the building)`: 
Rootless: containers started by a normal user. Root inside is the boss of the flat, not of the building. With a rootful engine, root inside is real root.

### Which powers?

- `capability — One slice of root's power, given on its own (like one key from the janitor's key ring)`: 
Next word: capability. One slice of root's power, given on its own. Like one key from the janitor's key ring.

Which capabilities does it hold? Cap e f f: the effective ones.

```console
$ podman top cf-agent capeff
EFFECTIVE CAPS
CHOWN,DAC_OVERRIDE,FOWNER,FSETID,KILL,NET_BIND_SERVICE,SETFCAP,SETGID,SETPCAP,SETUID,SYS_CHROOT
```

Eleven keys. Change owners, kill processes, switch users. A log reader needs none of these. Look for DAC override. It ignores file permissions, for reading and for writing.

### Which filter?

- `seccomp — A filter on the kernel calls a process may make (like a doorman with a list of doors you may not open)`: 
Last word: seccomp. A filter on the calls a process may make to the kernel. Like a doorman with a list of doors you may not open.

Is a seccomp filter on?

```console
$ podman top cf-agent seccomp
SECCOMP
filter
```

Filter: Podman's default profile. That default is a good one.

### So far

So far: the agent runs as root, with eleven capabilities. A seccomp filter is on. That one we keep. Next: where do these defaults come from? Then we take root away. If this is helping, subscribe: the next lesson makes the agent read every log without root.

### Where defaults come from

**Three sources of defaults**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 520}}}%%
flowchart LR
  I["<b>the image</b><br/>asks for user 0<br/>→ root"] --> C["<b>the running agent</b><br/>root, eleven capabilities,<br/>seccomp filter, two mounts"]
  E["<b>the engine</b><br/>default capability list<br/>default seccomp profile"] --> C
  Y["<b>your command</b><br/>-d, --name, the two -v"] --> C
  classDef src fill:#21262d,stroke:#8b949e,color:#ffffff
  classDef run fill:#3a2a0d,stroke:#d29922,color:#ffffff
  class I,E,Y src
  class C run
```

The image asked for user zero, root. The engine added capabilities and the filter. Our command added only the mounts.

Let's check the image. Podman image inspect prints its details. Grep keeps the user line.

```console
$ podman image inspect docker.io/fluent/fluent-bit:4.2.3 | grep User
               "User": "0",
          "User": "0",
```

User zero, twice: the image settings and its build history. User zero is root, and the image asks for it.

### Take root away

A first fix: a second copy, cf agent two, with dash dash user one thousand.

```console
$ podman run -d --name cf-agent2 --user 1000:1000 -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
41d19ac86ded77b9e89f2473ce753e9cf0194328b8e9e4b164952827b7c2d2f3
```

Which user now?

```console
$ podman top cf-agent2 user huser
USER        HUSER
ops    100999
```

Inside, user ops: number one thousand. On the host, a high number that owns nothing. Do the logs arrive?

```console
$ podman logs cf-agent2 2>&1 | grep -c order
0
```

Zero: it runs, and ships nothing. Why? Grep dash i finds error, in upper or lower case.

```console
$ podman logs cf-agent2 2>&1 | grep -i error
[2026/11/27 11:25:29.536156319] [error] [input:tail:tail.0] read error, check permissions: /var/log/acme-app/*.log
[2026/11/27 11:25:29.555557024] [ warn] [input:tail:tail.0] error scanning path: /var/log/acme-app/*.log
```

It cannot read the logs folder. Without root, the agent is blind.

### Recap

Recap. Podman top answers three questions: who, which powers, which filter. The user comes from the image. Capabilities and seccomp come from the engine. Dash dash user alone removes root. But the agent goes blind. Your challenge: start Alpine as cf try, running sleep three hundred. Ask it the three questions. The answer is in the demo repo.

### Where next

Next: the agent reads every log without root, with one single power. Subscribe, and that lesson finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
podman run -d --name cf-agent -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
podman logs cf-agent 2>&1 | grep -c order
podman top cf-agent user huser
podman top cf-agent capeff
podman top cf-agent seccomp
podman image inspect docker.io/fluent/fluent-bit:4.2.3 | grep User
podman run -d --name cf-agent2 --user 1000:1000 -v ./logs:/var/log/acme-app:ro -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro docker.io/fluent/fluent-bit:4.2.3
podman top cf-agent2 user huser
podman logs cf-agent2 2>&1 | grep -c order
podman logs cf-agent2 2>&1 | grep -i error
```

## Challenge

Your challenge: start Alpine as cf try, running sleep three hundred. Ask it the three questions. The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
