# Several Plays and become in One Ansible Playbook: Different Jobs for Different Servers, Explained Simply

![Several Plays and become in One Ansible Playbook: Different Jobs for Different Servers, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you do different things on different groups of servers, in one file? With several plays: each play picks its own hosts, and the plays run in order, top to bottom. Then become, in three places: on the whole play, on one task only, and become_user, to work as a user other than root. We prepare an app server and a database server with one playbook, and check owner and permissions on each. Lesson 12 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`site.yml`](site.yml)
- [`challenge-solution.yml`](challenge-solution.yml) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp ~/.ansible.cfg
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How do you do different things on different servers, in one file? The request: node zero one is the app server, node zero two the database. In the inventory, each one has its own group: app, and db. A playbook is a list of plays. The first play targets hosts app, with the tasks for the app server. Below it, a second play, with its own name, hosts db, and its own tasks. Ansible runs the plays in order, top to bottom. The first play works on node zero one, then the second on node zero two.

### The plan

Two plays in one file. become, in three places. And a check of owner and permissions on each server.

You will need lesson six, on groups. And lesson ten, on the parts of a play.

### become, three ways

Now become. It can go in three places, and each one means something different. On the play: every task of that play runs as root. The app server play needs root for everything, so it goes there. On a task: only that task runs as root. In the database play, creating the user needs root, so become is on that task alone. And become user: run the task as another user, not root. The data folder is created as acmedb, so acmedb owns it. The rule: give root only where it is needed. The narrower, the safer.

### Run it

```console
$ ssh node02 ls -ld /tmp/acmedb-data
```

After the run, we look at the result directly on the server.

- `ssh node02`: run one command on node02
ssh node zero two: run one command on that server.

- `ls -ld`: the folder itself: owner and permissions
ls dash l d: show the folder itself, with its owner and permissions.

- `/tmp/acmedb-data`: the folder made by become_user
And the folder our become user task created.

First, the groups.

```console
$ ansible-inventory --graph
```

app is node zero one, db is node zero two. Now the playbook.

```console
$ ansible-playbook site.yml
```

Two plays: the first on node zero one, the second on node zero two. One recap for both. And the owner of the data folder?

```console
$ ssh node02 ls -ld /tmp/acmedb-data
```

acmedb owns it, and only acmedb can enter it. become user worked.

### Recap

To recap: a playbook is a list of plays, run from top to bottom. Each play has its own hosts, and its own tasks. become goes on the play or on one task, and become user says as whom. Challenge: add a third play, for all servers, that writes the message of the day as root. Solution in the demo repository.

Now one playbook can prepare every kind of server. Next: restart a service only when its configuration really changed. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ssh node02 ls -ld /tmp/acmedb-data
ansible-inventory --graph
ansible-playbook site.yml
```

## Challenge

Challenge: add a third play, for all servers, that writes the message of the day as root. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
