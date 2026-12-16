# How Ansible Works: Control Node, SSH and Modules, Step by Step

![How Ansible Works: Control Node, SSH and Modules, Step by Step](img/thumbnail.jpg)

**Video:** https://youtu.be/6CYZRbgh36s

How Ansible works, explained simply: what actually happens when Ansible runs a task? We follow one task from start to end. Two kinds of machines (the control node, and managed nodes that need only SSH and Python: agentless), then the six steps: read the inventory, open SSH, send the module (a small Python program), run it with sudo if asked, get a JSON answer (ok, changed or failed), clean up. Then the most important idea: a module describes the state you want, not a command to repeat. Finally we see it for real: we keep the module file on the server and find the Python program Ansible sent. Lesson 3 of "Ansible from Zero to RHCE (EX294)". No experience needed.

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
ssh node01 'rm -rf .ansible/tmp' >/dev/null 2>&1 || true
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How Ansible works, explained simply. What actually happens when Ansible runs a task? We follow one, step by step. First, two kinds of machines. The control node: where Ansible is installed, with your playbooks and your inventory. And the managed nodes: the servers you want to change. Many tools install an agent on every server: a program that is always running, waiting for orders. Ansible does not. On the managed nodes, it needs only two things Linux servers already have: SSH, and Python. That is why we call it agentless: nothing to install on the servers, and nothing running while Ansible is idle.

### One task, six steps

Now one task, from start to end. Our task: the ping module, on node zero one. Step one: Ansible reads the inventory, to know which servers the task is for. Step two: it opens an SSH connection, as the user set in the configuration. Here, ops. Step three: it sends the module, a small Python program, packed into one file in a temporary folder. Step four: it runs that program on the server, with Python. With sudo, if the task asks for become. Step five: the module checks the current state, changes only what differs, and answers with a short report in JSON: ok, changed, or failed. Step six: the temporary file is deleted, and the answer is printed on the control node. With many servers, it does this on several at once: five by default. That setting is called forks.

### The state, not the command

One more idea, the most important one. A module does not repeat a command blindly: it describes the state you want. A shell command, like useradd alice, works the first time. The second time, it fails: the user already exists. The user module says something different: alice must be present. First run: it creates her, and reports changed. Second run: she is already there, so it does nothing, and reports ok. That is idempotency. Lesson eleven proves it on the lab.

### See it for real

```console
$ ANSIBLE_KEEP_REMOTE_FILES=1 ansible node01 -m ping
```

To see step three for real, we ask Ansible not to delete the module this time.

- `ANSIBLE_KEEP_REMOTE_FILES=1`: for this run only: keep the temporary files
Ansible keep remote files equals one: for this run only, do not delete the temporary files.

- `ansible node01`: a one-off task, on node01
ansible node zero one: a one-off task, on node zero one.

- `-m ping`: the module to send: ping
Dash m ping: the module to send. It tests the login and Python, and answers pong.

First, a normal run.

```console
$ ansible node01 -m ping
```

Pong. Is anything left on node zero one?

```console
$ ssh node01 'find .ansible/tmp -name "AnsiballZ_*"'
```

Nothing: step six cleaned up. Now the same task, keeping the files.

```console
$ ANSIBLE_KEEP_REMOTE_FILES=1 ansible node01 -m ping
```

Pong again. And now we look again.

```console
$ ssh node01 'find .ansible/tmp -name "AnsiballZ_*"'
```

There it is: AnsiballZ ping dot py, in a temporary folder. Its first line shows what it is.

```console
$ ssh node01 'head -1 .ansible/tmp/*/AnsiballZ_ping.py'
```

A Python program. Ansible wrote it, sent it over SSH, and node zero one ran it. Exactly the six steps.

### Recap

To recap: a control node, and managed nodes that need only SSH and Python. Each task: inventory, SSH, send the module, run it, get a JSON answer, clean up. And a module describes the state, so it is safe to run again. Challenge: do the same with the command module, running uptime, and find the file it left. Solution in the demo repository.

Now you know what happens behind every task. Next question: how do you read and write the files Ansible uses? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ANSIBLE_KEEP_REMOTE_FILES=1 ansible node01 -m ping
ansible node01 -m ping
ssh node01 'find .ansible/tmp -name "AnsiballZ_*"'
ssh node01 'head -1 .ansible/tmp/*/AnsiballZ_ping.py'
```

## Challenge

Challenge: do the same with the command module, running uptime, and find the file it left. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
