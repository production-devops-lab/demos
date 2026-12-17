# Preparing Ansible Managed Nodes: SSH Keys, sudo and become, Explained Simply

![Preparing Ansible Managed Nodes: SSH Keys, sudo and become, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

What does a server need before Ansible can manage it? A checklist of five: an SSH server, a dedicated automation user, login with a key instead of a password, sudo without a password (that is what become uses), and Python. We see how a key login really works (private key, public key, authorized_keys, a challenge only the private key can answer), the exact commands to prepare a real server (useradd, a sudoers.d file checked with visudo, ssh-keygen, ssh-copy-id), and then we check every item of the list on a lab server, ending with a ping that proves them all at once. The lab script that prepares two nodes on one Linux machine is in the demos repo. Lesson 7 of "Ansible from Zero to RHCE (EX294)".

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
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Preparing managed nodes: what does a server need, before Ansible can manage it? A new server just arrived. Here is the checklist. One: an SSH server, reachable from the control node. That is the road Ansible travels. Two: a user just for automation. Not root, and not your personal account. Ours is called ops. Three: login with a key, not a password. The control node keeps a private key; the server keeps the matching public key. Four: sudo without a password, for that user. That is what become uses to do the work as root. And five: Python, which most Linux servers already have. Everything else, Ansible brings at every run.

### The plan

Now: how a key login really works. The commands to prepare a real server. And we check every item of the list on the lab.

You will need lesson three: why Ansible needs only SSH and Python. And lesson five: remote user and become, in ansible dot cfg.

### Key login

How does a key login work? The control node creates a key pair: a private key, which never leaves it, and a public key. The public key is copied to the server, into a file called authorized keys, in the home folder of ops. At login, the server sends a challenge: a puzzle that only the matching private key can solve. The control node solves it, and the server checks the answer with the public key. ops is in. No password traveled, and nobody had to type one.

### On a real server

On a real server, it takes a few commands, once. As root on the server: useradd ops creates the automation user. Then a small file in slash etc slash sudoers dot d: ops may run any command as root, and sudo never asks ops to type anything. Always check that file with visudo, dash c. A typo in a sudoers file can lock sudo for everyone. Then, on the control node, as yourself: ssh keygen creates the key pair. Once is enough. And ssh copy id copies the public key into the authorized keys of ops, on the server. Our lab script does exactly this, for two nodes, on one Linux machine. It is one command, and it is in the demo repository.

### Check the list

Now we check the list on node zero one. Key login: we connect, and ask who we are.

```console
$ ssh node01 whoami
```

ops, and no password was asked. Here is the public key file.

```console
$ ssh node01 'ls -l .ssh/authorized_keys'
```

Only ops can read or write it. SSH insists on that. Next: sudo, with dash n, which means never ask for a password.

```console
$ ssh node01 sudo -n whoami
```

root, without a password. Python?

```console
$ ssh node01 python3 --version
```

Python three is there. Every item checked. And one ping proves them all at once.

```console
$ ansible node01 -m ping
```

pong. This server is ready to be managed.

### Recap

To recap: SSH, a dedicated user, a key, sudo without a password, and Python. The private key stays on the control node; the public key goes into authorized keys. And always check a sudoers file with visudo. Challenge: verify node zero two with the same five checks. Solution in the demo repository.

Your servers are ready. Next question: how do you change many servers with one single line? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ssh node01 whoami
ssh node01 'ls -l .ssh/authorized_keys'
ssh node01 sudo -n whoami
ssh node01 python3 --version
ansible node01 -m ping
```

## Challenge

Challenge: verify node zero two with the same five checks. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
