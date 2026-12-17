# Ansible Inventory Explained Simply: Groups, Ranges and Patterns

![Ansible Inventory Explained Simply: Groups, Ranges and Patterns](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you tell Ansible exactly which servers to touch? With an inventory: the list of your servers and the groups they belong to. We build one as a picture first (web, db, a group of groups called prod, staging, and the group all), then as a real INI file (node[01:02] ranges, [prod:children]), and pick servers with patterns: one group, web:db (either), all:!staging (all but), prod:&web (both), and --limit. Proof with ansible-inventory --graph and --list-hosts, then a real ping. Lesson 6 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`acme.ini`](acme.ini)
- [`ansible.cfg`](ansible.cfg)
- [`lab/up.sh`](lab/up.sh)
- [`challenge-solution.ini`](challenge-solution.ini) (solution of the challenge: try it yourself first)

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

How do you tell Ansible exactly which servers to touch? With an inventory: the list of your servers, and the groups they belong to. Here are four servers. Two web servers, one database, and one test machine. Groups name them by role. web holds node zero one and node zero two. db holds db zero one. A group can also contain other groups. prod contains web and db: three servers, without listing them again. staging holds the test machine. And every server is always in one more group, called all.

You will need lesson three, with our first ping. And lesson five: the inventory setting in ansible dot cfg.

### The inventory file

Now the same picture, as a file. Ansible reads it as an INI file: a group name in square brackets, then its servers, one per line. Square brackets, web: the group starts. One line for two servers: node, then zero one colon zero two in brackets, is a range. It means node zero one and node zero two. The db group, with db zero one. prod, colon, children. The word children says: the lines below are groups, not servers. So prod is web plus db. And staging, with the test machine. The group all is never written: it always exists. The same inventory can also be written in YAML: same groups, another syntax. We use INI, the shortest to write.

### Patterns

Every Ansible command starts by choosing servers, with a pattern. The simplest pattern is just a group name. web: node zero one and node zero two. Two names with a colon mean either one: web colon db is every server in web, or in db. An exclamation mark means but not: all, colon, not staging, is everything except the test machine. And an ampersand means both: prod colon and web is the servers in prod that are also in web. One more tool: dash dash limit narrows any command or playbook further, for one run. You will use it all the time.

### Prove it

```console
$ ansible-inventory --graph
```

Ansible can draw the inventory it reads, as a tree.

- `ansible-inventory`: show the inventory, as Ansible reads it
ansible inventory: shows the inventory, exactly as Ansible reads it.

- `--graph`: draw it as a tree of groups
Dash dash graph: draw it as a tree of groups.

```console
$ ansible 'all:!staging' --list-hosts
```

And it can tell you which servers a pattern selects, without touching them.

- `'all:!staging'`: the pattern, in quotes for the shell
The pattern, in single quotes, so the shell does not touch the exclamation mark.

- `--list-hosts`: only list the servers: run nothing
Dash dash list hosts: only list the servers it would use. Nothing runs.

First, the tree.

```console
$ ansible-inventory --graph
```

The same picture: all, then prod with web and db inside, then staging. The range became node zero one and node zero two. Now a pattern.

```console
$ ansible 'all:!staging' --list-hosts
```

Three servers: everything but staging. And the either pattern.

```console
$ ansible 'web:db' --list-hosts
```

The same three, for a different reason. Finally, a real command on the web group.

```console
$ ansible web -m ping
```

Both web servers answer. The other two are only names in our file: we never touched them.

### Recap

To recap: groups by role and environment, and children for groups of groups. Patterns: colon for either, colon exclamation for but not, colon ampersand for both. And check before you run, with graph and list hosts. Challenge: add a group called london, with node zero two and db zero one. Then list the prod servers in london. Solution in the demo repository.

Now you can choose exactly which servers to touch. Next question: what does a server need before Ansible can manage it? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-inventory --graph
ansible 'all:!staging' --list-hosts
ansible 'web:db' --list-hosts
ansible web -m ping
```

## Challenge

Challenge: add a group called london, with node zero two and db zero one. Then list the prod servers in london. Solution in the demo repository.

When you have tried: [`challenge-solution.ini`](challenge-solution.ini).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
