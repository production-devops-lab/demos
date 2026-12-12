# Environment Variables Are Not Secret (podman inspect Shows Them)

![Environment Variables Are Not Secret (podman inspect Shows Them)](img/thumbnail.jpg)

**Video:** https://youtu.be/GsZhH_HXX4w

The log agent needs a key to send logs, so someone passed it with -e. podman inspect reads it back in clear text, twice: from the container's settings and from the command that created it. We move the key into a Podman secret with type=env and check again: on this Podman version, inspect still shows the value. Always check, never assume. Then type=mount, Podman's default: the key becomes a file in /run/secrets, and we count it in inspect and in the environment. Zero and zero. Rootless Podman, a fake key, real outputs. The lab, the challenge and its solution are in the demos repo.

## Files in this folder

- [`fluent-bit.conf`](fluent-bit.conf)
- [`start-agent-secret.sh`](start-agent-secret.sh)
- [`start-agent.sh`](start-agent.sh)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)
- [`cleanup.sh`](cleanup.sh)
- [`setup.sh`](setup.sh)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

The outputs below were captured for real on the lab cluster. On yours, names, ages, IPs and ports will differ; everything else should match.

## The lesson, step by step

The same explanations as the video, with every command and its real output. Read it, then run it yourself.

Our agent needs a key to send logs, so we passed it as an environment variable. Podman inspect reads it back in clear text. Then we try a Podman secret, and check what it really hides.

You will need lessons one to three of this case. And processes and scripts: Linux from Zero, Shell Scripting from Zero. To follow along: Podman, as a normal user. Or just watch.

### The plan

First, how the key reaches the agent. Then we read it back. We move it into a Podman secret, and check. And we find where the key is really out of sight.

### The key

- `environment variable — A name and a value handed to a program when it starts (like a sticky note on the program's lunch box)`: 
An environment variable: a name and a value, handed to a program when it starts. A sticky note on its lunch box.

```
[INPUT]
    Name            tail
    Path            /var/log/acme-app/*.log
[OUTPUT]
    Name    http
    Match   *
    Host    logs.example.com
    Port    443
    tls     On
    Header  X-Acme-Key ${ACME_LOG_KEY}
```

The same input as before: every acme app log. The output sends records over HTTPS to a log service. Each request carries our key. Dollar, braces: read it from the environment variable ACME log key.

The start command grew. From lesson one: in the background, with a name. From lesson two: a normal user, with one capability. From lesson three: no new privileges. Too long to type: it lives in a script.

```
#!/usr/bin/env bash
# Start the hardened log agent (lessons 1 to 3), with its key in an environment variable.
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro \
  -e ACME_LOG_KEY=demo-key-not-real \
  docker.io/fluent/fluent-bit:4.2.3
```

The hardened start we built. Each backslash continues the command on the next line. And the new line. Dash e sets an environment variable: ACME log key. This key is fake, for the lab.

### Read it back

We start the agent with the script.

```console
$ bash start-agent.sh
f9ce86ae7b350d1bbe7ccb5e633f94e26d891a9a7cb90229bb9be62ea1379e23
```

```console
$ podman inspect cf-agent | grep ACME_LOG_KEY
```

- `podman inspect cf-agent`: every detail of the container
Who can see the key? Podman inspect prints every detail of a container.

- `|`: pipe: hand the output on
The pipe hands that long output to the next program.

- `grep ACME_LOG_KEY`: keep the lines with our variable
Grep keeps only the lines with our variable.

Let's run it.

```console
$ podman inspect cf-agent | grep ACME_LOG_KEY
                    "ACME_LOG_KEY=demo-key-not-real",
                    "ACME_LOG_KEY=demo-key-not-real",
```

The key, in clear text, twice. Once in the container's settings, once in the command that created it.

### So far

So far: dash e puts the key in the container's settings, twice. Anyone who runs Podman as this user can read it. And anyone who gets the script. Next: a Podman secret, and what it really hides. If this is helping, subscribe: next, a setting that was silently ignored.

### A Podman secret

- `Podman secret — A value Podman stores apart and hands to a container (like a sealed envelope, opened only inside)`: 
A Podman secret is a value Podman stores apart, and hands to a container when it starts. A sealed envelope, opened only inside.

The lab put the fake key in a file, log key dot t x t. Podman secret create stores its content under a name.

```console
$ podman secret create acme_log_key log-key.txt
dc100359af49e3c4bb903b3aa
```

Podman answers with an ID. The value is never printed.

```
#!/usr/bin/env bash
# The same start, with the key from the Podman secret acme_log_key.
podman run -d --name cf-agent \
  --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  --security-opt no-new-privileges \
  -v ./logs:/var/log/acme-app:ro \
  -v ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro \
  --secret acme_log_key,type=env,target=ACME_LOG_KEY \
  docker.io/fluent/fluent-bit:4.2.3
```

The same hardened start. Dash dash secret replaces dash e: our secret, as an environment variable with the same name.

Podman r m dash f stops and deletes the old agent. The new script starts the new one.

### Check it

Out with the old agent.

```console
$ podman rm -f cf-agent
cf-agent
```

And start the new one.

```console
$ bash start-agent-secret.sh
c5fe7c0638566943ede70f8b11a4cf9edaeb0861b0348fe3553b89ef50ea03d1
```

Is the key gone from inspect? The same check as before.

```console
$ podman inspect cf-agent | grep ACME_LOG_KEY
                    "ACME_LOG_KEY=demo-key-not-real"
                    "acme_log_key,type=env,target=ACME_LOG_KEY",
```

Two lines. The second names our secret, with type env and the target. The first is the key itself, still in clear text. On this Podman version, type env did not hide it from inspect. Always check, never assume.

### A file

Plan B. Dash dash secret with only a name means type mount, the default. The key becomes a file in slash run slash secrets. The Fluent Bit image has no shell and no ls, so we test with Alpine.

```console
$ podman run -d --name cf-try --secret acme_log_key docker.io/library/alpine:3.20 sleep 300
```

- `podman run -d --name cf-try`: in the background, named cf-try
Podman run, in the background, named cf try.

- `--secret acme_log_key`: our secret, as a file (default)
Our secret, with no type: a file.

- `docker.io/library/alpine:3.20`: a tiny Linux image
Alpine, a tiny Linux image with a shell.

- `sleep 300`: keep it running 5 minutes
Sleep three hundred keeps it running, so we can look inside.

Two small tools. Grep dash c counts the matching lines. Zero means none. Podman exec runs a command inside a running container.

We start the test container.

```console
$ podman run -d --name cf-try --secret acme_log_key docker.io/library/alpine:3.20 sleep 300
340b4c6cc3310488a67bd006e95840bea4fdad166b547bb3407a94be54c116d8
```

Does inspect show the key's value? Grep dash c counts the lines that contain it.

```console
$ podman inspect cf-try | grep -c demo-key-not-real
0
```

Zero. The value is nowhere in inspect.

So where is it? We list slash run slash secrets, inside the container.

```console
$ podman exec cf-try ls -l /run/secrets
total 4
-r--r--r--    1 root     root            17 Dec 11 09:40 acme_log_key
```

One file, with the name of our secret, ACME log key. And the environment? Env prints it. Grep dash c counts our variable.

```console
$ podman exec cf-try env | grep -c ACME_LOG_KEY
0
```

Zero. Not in the environment either.

What just happened: with type mount, the key is a file. Zero in inspect, zero in the environment. So the agent should read its key from a file, when the tool supports it. Check, then count.

### Recap

Recap. Dash e: inspect shows the key, twice. Type env: on this Podman, still in inspect. Type mount, the default: a file. Zero in inspect and in the environment. Your challenge: start cf try with the secret as type env. Where is the key now? The answer is in the demo repo.

### Where next

Next: a setting the agent silently ignored, and every log line arrived twice. Subscribe, and that lesson finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
bash start-agent.sh
podman inspect cf-agent | grep ACME_LOG_KEY
podman secret create acme_log_key log-key.txt
podman rm -f cf-agent
bash start-agent-secret.sh
podman run -d --name cf-try --secret acme_log_key docker.io/library/alpine:3.20 sleep 300
podman inspect cf-try | grep -c demo-key-not-real
podman exec cf-try ls -l /run/secrets
podman exec cf-try env | grep -c ACME_LOG_KEY
```

## Challenge

Your challenge: start cf try with the secret as type env. Where is the key now? The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
