# Why Automate? Ten Servers by Hand vs One Ansible Playbook

![Why Automate? Ten Servers by Hand vs One Ansible Playbook](img/thumbnail.jpg)

**Video:** https://youtu.be/PFuLhVP1lEs

Why automate at all? One small change on ten servers, by hand: ten logins, fifty steps, fifty chances to slip. We watch drift happen (a typo here, a forgotten server there), then see it for real on two lab servers whose welcome messages no longer match, and fix both with one Ansible playbook: the server that was already right is left alone, the one that drifted is corrected. Then what automation gives you (the same everywhere, repeatable, a readable record, the same effort for ten or a thousand servers) and the catch: it repeats mistakes just as fast. Lesson 2 of "Ansible from Zero to RHCE (EX294)". No experience needed.

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/drift.sh`](lab/drift.sh)
- [`lab/up.sh`](lab/up.sh)
- [`motd.yml`](motd.yml)
- [`challenge-solution.md`](challenge-solution.md) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
bash lab/drift.sh
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Why automate? Picture ten servers, and one small change: the welcome message every user sees when they log in. By hand, that is ten logins. On each server: log in, edit the file, save, check, log out. Five steps, ten times: fifty steps. Fifty chances to slip. On server seven, a typo. Server nine, you forgot: someone called you halfway. Now the ten servers are no longer the same. That has a name: drift. Nobody notices, until something breaks. And next month, the same change again. Will you remember exactly what you did? Automation turns it around. You write the steps once, in a file, and a program repeats them the same way on every server. Run it again, and nothing happens where everything is already right. Only what is different gets fixed. That file is a playbook, and the program is Ansible. And the file is also a record: anyone can read what was done.

### The plan

Now we see drift for real, on two lab servers. We fix both with one playbook. And then: what you gain, and the catch.

You need nothing installed today: just watch. Your own lab arrives in lesson seven. And do not worry about the playbook syntax yet: lesson ten reads it line by line.

### Drift, for real

Our lab has two servers. Someone set the welcome message by hand, on both. We read it on node zero one.

```console
$ ssh node01 cat /etc/motd
```

Maintenance on Sundays, at two in the morning. Now node zero two.

```console
$ ssh node02 cat /etc/motd
```

Twenty hundred: eight in the evening. A typo, made by hand. Here is the playbook that describes the message once.

```console
$ cat motd.yml
```

One task: write the file, with this exact content, on all hosts. Now we run it.

```console
$ ansible-playbook motd.yml
```

node zero one says ok: it was already right, so nothing was touched. node zero two says changed: the typo is gone. Let's check.

```console
$ ssh node02 cat /etc/motd
```

Two in the morning, on both servers. And if we ran it again, both would simply say ok.

### What you gain

So what do you gain? First: every server ends up the same. No drift. Second: it is repeatable. Next month, you run the same file again. Third: the file is a record. A colleague can read exactly what will be done, and review it before it runs. Fourth: ten servers or a thousand, the effort to write it is the same. And the catch: automation repeats mistakes too, just as fast. A wrong playbook is wrong everywhere. That is why, in lesson fourteen, we learn to preview every change before it happens.

### Recap

To recap: by hand, many steps, many slips, and servers drift apart. A playbook is written once, runs everywhere, and is safe to run again. Challenge: pick one job you repeat on several machines, and write it down as steps. In a few lessons, it becomes your first playbook.

Write it once, run it everywhere. Next question: what actually happens when Ansible runs a task? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ssh node01 cat /etc/motd
ssh node02 cat /etc/motd
cat motd.yml
ansible-playbook motd.yml
```

## Challenge

Challenge: pick one job you repeat on several machines, and write it down as steps. In a few lessons, it becomes your first playbook.

When you have tried: [`challenge-solution.md`](challenge-solution.md).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
