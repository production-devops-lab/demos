# Ansible Check Mode and Diff: See Every Change Before It Happens, Explained Simply

![Ansible Check Mode and Diff: See Every Change Before It Happens, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you see what a playbook would change, before it changes anything? With --check, a dry run where every task says what it would do and nothing is touched, and --diff, which shows the exact lines before and after. We change one setting in a config file, preview it on all servers, prove that check mode wrote nothing, read the diff on one server with --limit, see why command and shell are skipped in check mode, and end with a safe routine for every change. Lesson 14 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`config.yml`](config.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp ~/.ansible.cfg
sed 's/workers=8/workers=4/' config.yml > /tmp/config-old.yml && ansible-playbook /tmp/config-old.yml >/dev/null 2>&1
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How do you see what a playbook would change, before it changes anything? The request: in the config of acme app, workers four becomes workers eight. Dash dash check runs the playbook as a dry run. Every task says what it would do, and nothing is changed on any server. command and shell are skipped in check mode: they cannot predict what they would do. Dash dash diff shows the exact lines, before and after. A minus for the old line, a plus for the new one. Together, and on one server first, with dash dash limit. That is the safest way to start any change.

### The plan

The playbook says eight, the servers still run four. We preview it, with check, then diff on one server. And we run it for real.

You will need lesson thirteen, on handlers. And lessons ten and eight: running a playbook, and check with ad hoc commands. And grep, to find a line in a file.

### Preview it

We already changed the playbook. It now says workers eight.

```console
$ grep workers config.yml
```

But the servers still run with workers four, from an earlier run.

```console
$ ssh node01 cat /etc/acme-app.conf
```

Now a dry run, on all servers.

```console
$ ansible-playbook config.yml --check
```

The task would change. The handler is skipped: it is a shell command. Did anything change on node zero one?

```console
$ ssh node01 cat /etc/acme-app.conf
```

Still workers four. Check mode wrote nothing.

```console
$ ansible-playbook config.yml --check --diff --limit node01
```

Three options together: the safe first look at any change.

- `--check`: a dry run: nothing is changed
Dash dash check: a dry run, nothing is changed.

- `--diff`: show the lines before and after
Dash dash diff: show the lines, before and after.

- `--limit node01`: only this server, even if hosts says web
Dash dash limit node zero one: only this server, even though the play says hosts web.

### Run it

The preview, on node zero one.

```console
$ ansible-playbook config.yml --check --diff --limit node01
```

One line changes, exactly the one we wanted. Now for real, on all servers, and with diff to keep a record.

```console
$ ansible-playbook config.yml --diff
```

The same diff, now applied on both servers, and the handler restarted acme app.

### The safe routine

So, a routine for every change. One: preview it on one server, with check, diff and limit. Two: read the diff. Only the lines you expected? Anything else is a surprise to understand first. Three: run it for real, with diff, so the output records what changed. And four: remember what check mode cannot see. command and shell are skipped, so their effect is not in the preview.

### Recap

To recap: check shows what would change, and touches nothing. diff shows the exact lines, and limit lets you start with one server. command and shell are skipped in check mode. Challenge: add log level info to the config, preview it on node zero two only, then apply it. Solution in the demo repository.

Now you can see every change before it happens. Next: variables, and which value wins when it is defined in two places. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
grep workers config.yml
ssh node01 cat /etc/acme-app.conf
ansible-playbook config.yml --check
ansible-playbook config.yml --check --diff --limit node01
ansible-playbook config.yml --diff
```

## Challenge

Challenge: add log level info to the config, preview it on node zero two only, then apply it. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
