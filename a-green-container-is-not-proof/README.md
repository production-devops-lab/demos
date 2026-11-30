# A Green Container Is Not Proof: Verify Every Change End to End

![A Green Container Is Not Proof: Verify Every Change End to End](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

A one-line config change, made with sed, an agent restarted, a container that shows Up: change closed. Half the logs never arrived. We reproduce it: sed finds no line to change, says nothing and exits 0, and the container is green because it runs, not because it works. Then two habits that catch it every time: check each edit with grep -n (exit code 1 = the line is not there), and check delivery end to end with a marker line you write at one end and find at the other. The last lesson of case 1. Rootless Podman, real outputs. The lab, the challenge and its solution are in the demos repo.

## Files in this folder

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

We changed one line on the agent, restarted it, and it came back green. Half the logs never arrived. Today: two habits that catch this, every time.

You will need lessons one to five of this case. And searching text with grep, from Linux from Zero. To follow along: Podman, as a normal user. Or just watch.

### The plan

First, a one-line change, made with sed. Then a green container, and missing logs. Why sed said nothing. And two checks: the edit, then the delivery.

### The change

```
[SERVICE]
    Flush  1
[INPUT]
    Name            tail
    Path            /var/log/acme-app/app.log
    Read_from_Head  On
    DB              /var/lib/fluent-bit/acme-tail.db
[OUTPUT]
    Name    stdout
    Match   *
    Format  json_lines
```

Our fixed config from lesson five, with the bookmark file in the tail input. Look at the path: one file, app dot log. Acme app now writes a second log, payments dot log.

- `sed — A stream editor: changes text in files from the command line (like find and replace, without opening the file)`: 
The change request: read every dot log file. The engineer uses sed, a stream editor. Find and replace, without opening the file.

```console
$ sed -i 's|^Path .*|Path /var/log/acme-app/*.log|' fluent-bit.conf && echo done
```

Here is the command, piece by piece.

- `sed -i`: edit the file in place
Sed dash i: edit the file in place.

- `s|`: substitute; | separates the parts
S means substitute. The bar separates its parts.

- `^Path .*`: a line that STARTS with Path
Caret Path, dot star: a line that starts with Path, then anything.

- `Path /var/log/acme-app/*.log`: the new line
The new line: every dot log file of acme app.

- `fluent-bit.conf`: the file to edit
The file to edit.

- `&& echo done`: print done if sed succeeded
And and, echo done: print done if sed succeeded.

The agent runs, started as in lesson five.

```console
$ bash start-agent.sh
e0510051f7effa5bc4ca57b17d4e4ed57578763368f322e13ff142a1760c82b7
```

Now the change.

```console
$ sed -i 's|^Path .*|Path /var/log/acme-app/*.log|' fluent-bit.conf && echo done
done
```

Done. No error. The edit looks finished.

Most people stop at two checks. First, a restart, to load the new config. Then podman p s, filtered to our agent: is it up?

The restart.

```console
$ podman restart cf-agent
cf-agent
```

Is it running?

```console
$ podman ps --filter name=cf-agent
CONTAINER ID  IMAGE                              COMMAND               CREATED         STATUS        PORTS       NAMES
e0510051f7ef  docker.io/fluent/fluent-bit:4.2.3  /fluent-bit/bin/f...  29 seconds ago  Up 7 seconds              cf-agent
```

Status: up, green. The change is closed, and half the logs are missing.

### The real test

- `end-to-end check — Send a known line in at one end, find it at the other (like posting a letter to yourself)`: 
The real test is an end-to-end check. Send a known line in at one end, and find it at the other. Like posting a letter to yourself.

Our check has two ends. At one end, we write a known order into the new log. At the other end, our delivery check from lesson one, for that order only.

We play acme app: echo writes a new order into payments dot log. Two greater than signs append.

```console
$ echo '2026-11-20T10:00:00Z INFO order 2001 paid' >> logs/payments.log
```

Did order two thousand and one arrive? Our delivery check, for that order.

```console
$ podman logs cf-agent 2>&1 | grep -c 'order 2001'
0
```

Zero. The container is green, and payments never arrive.

### So far

So far: sed said done, and the container is up. The marker line never arrived. Next: what sed really did, and the two habits. If this is helping, subscribe: more Production Case Files are coming.

### What sed did

Did the edit happen? Grep dash n prints matching lines with their number. We search the same pattern sed used.

```console
$ grep -n '^Path' fluent-bit.conf
```

Nothing, and exit code one: no line starts with Path. So sed had nothing to replace. Without the caret, anywhere on the line?

```console
$ grep -n Path fluent-bit.conf
5:    Path            /var/log/acme-app/app.log
```

Line five. Four spaces before Path. The line was never changed.

Why did sed say nothing? For sed, no match is not an error. Exit code zero. So and and echo done proves that sed ran. Not that it changed anything. Grep is honest: found is exit zero, not found is exit one.

### The fix

```console
$ sed -i 's|^ *Path .*|    Path  /var/log/acme-app/*.log|' fluent-bit.conf
```

One change in the pattern.

- `^ *Path .*`: start, any spaces, then Path
Caret, space, star: the start of the line, then any number of spaces, then Path.

- `    Path  /var/log/acme-app/*.log`: the new line, indented
The new line keeps its four spaces, like its neighbours.

The fixed sed.

```console
$ sed -i 's|^ *Path .*|    Path  /var/log/acme-app/*.log|' fluent-bit.conf
```

Habit one: check the edit.

```console
$ grep -n Path fluent-bit.conf
5:    Path  /var/log/acme-app/*.log
```

Line five now reads every dot log file. The edit happened. Now the restart.

```console
$ podman restart cf-agent
cf-agent
```

Habit two: a new marker, order two thousand and two.

```console
$ echo '2026-11-20T10:05:00Z INFO order 2002 paid' >> logs/payments.log
```

Did it arrive?

```console
$ podman logs cf-agent 2>&1 | grep -c 'order 2002'
1
```

One. The marker made it, from the log file to the agent's output. Now the change is done.

Two habits. After every edit, grep dash n the line you changed. After every restart, write a marker line, and find it at the far end. Up means running. It does not mean working.

### Recap

Recap. Sed with no match is silent, with exit code zero. Grep dash n proves the edit. A marker line proves the delivery. Case one closed: not root, one capability, hardened, no plain keys, no duplicates. Proven. Your challenge: write a check that fails when no line sets the path to star dot log. The answer is in the demo repo.

### Where next

Where next? The whole case is in the Production Case Files playlist. And the next case: a new real problem, solved step by step.

Subscribe, and the next case file finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
sed -i 's|^Path .*|Path /var/log/acme-app/*.log|' fluent-bit.conf && echo done
bash start-agent.sh
podman restart cf-agent
podman ps --filter name=cf-agent
echo '2026-11-20T10:00:00Z INFO order 2001 paid' >> logs/payments.log
podman logs cf-agent 2>&1 | grep -c 'order 2001'
grep -n '^Path' fluent-bit.conf
grep -n Path fluent-bit.conf
sed -i 's|^ *Path .*|    Path  /var/log/acme-app/*.log|' fluent-bit.conf
echo '2026-11-20T10:05:00Z INFO order 2002 paid' >> logs/payments.log
podman logs cf-agent 2>&1 | grep -c 'order 2002'
```

## Challenge

Your challenge: write a check that fails when no line sets the path to star dot log. The answer is in the demo repo.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
