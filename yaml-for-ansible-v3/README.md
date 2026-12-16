# YAML for Ansible, Explained Simply: Keys, Lists and Spaces

![YAML for Ansible, Explained Simply: Keys, Lists and Spaces](img/thumbnail.jpg)

**Video:** https://youtu.be/4_W7GXP5sXA

YAML for Ansible, explained simply: how to read and write the files Ansible uses. We turn a plain note about a server into YAML, one rule at a time: key, colon, space, value; lists with a dash; nesting with spaces (never tabs). Then the type traps that break real playbooks: a version like 1.10 that becomes 1.1, and yes or no that become true or false, and when quotes are required. Then we read a real playbook part by part, and let ansible-playbook --syntax-check find a single extra space. Lesson 4 of "Ansible from Zero to RHCE (EX294)". No experience needed.

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`broken.yml`](broken.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`motd.yml`](motd.yml)
- [`server.yml`](server.yml)
- [`challenge-solution.yml`](challenge-solution.yml) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

YAML for Ansible, explained simply: how to read and write the files Ansible uses. Playbooks, variable files and many inventories are all written in YAML. YAML is just a way to write down facts, so that both people and programs can read them. Here is a note about one server. First rule: a key, a colon, a space, and a value. name, colon, space, node zero one. One fact per line. role: app. Second rule: a list. The key packages, then one item per line, each starting with a dash and a space. The items sit two spaces to the right of their key. Those spaces tell YAML what belongs to what. Third rule: nesting. A key can hold other keys, indented under it. backup holds enabled, and hour. Use spaces, never tabs, and keep the same number of spaces at each level.

### The plan

Next: the traps of text, numbers, true and false. Then we read a real playbook, part by part. And we let Ansible find a single extra space.

You will need the playbook from lesson two. And a text editor set to insert spaces, not tabs.

### The type traps

YAML guesses the type of every value. Most of the time, it guesses what you want. eighty eighty is a number. true is a boolean: a yes or no answer, for a program. But a version like one point ten, without quotes, is read as a number: one point one. In quotes, it stays text. In Ansible files, an unquoted yes or no also becomes true or false. When you mean the word, use quotes. And a value that contains a colon and a space, or starts with curly braces, must be in quotes too. So, a simple habit: when in doubt, quote text. Quotes never hurt a text value.

### Read a playbook

With three rules, you can already read the playbook from lesson two. The whole file is a list: the dash at the left edge starts a play. Here there is one. The play is a set of keys: name, hosts, and tasks. tasks holds a list again: one dash per task. The task has a name, and a module key, with the module's options nested under it. And the pipe after content means: the lines below are one block of text, kept exactly as written.

### Let Ansible check it

```console
$ ansible-playbook --syntax-check broken.yml
```

Ansible can check a playbook without running anything.

- `ansible-playbook`: the command that runs playbooks
ansible-playbook: the command that runs playbooks.

- `--syntax-check`: only read and check the file: run nothing
Dash dash syntax check: only read and check the file. Nothing runs.

- `broken.yml`: the file to check
And the file to check.

First, our good playbook.

```console
$ ansible-playbook --syntax-check motd.yml
```

It just prints the name: the file is valid. Now a copy with one single extra space.

```console
$ cat broken.yml
```

Line five has one space too many.

Let's check it.

```console
$ ansible-playbook --syntax-check broken.yml
```

YAML stopped at line five. The explanation is confusing: that extra space made line five part of the task name above. But the line number is right: always look at the indentation there first.

### Recap

To recap: key, colon, space, value. Lists with a dash. Nesting with spaces, never tabs. Quote text that looks like a number or a yes, or that contains colon space. And check a playbook with syntax check before you run it. Challenge: add a list of two users to server dot yml, each with a name and a shell. Solution in the demo repository.

Now you can read and write YAML. Next question: which settings is Ansible really using? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook --syntax-check broken.yml
ansible-playbook --syntax-check motd.yml
cat broken.yml
```

## Challenge

Challenge: add a list of two users to server dot yml, each with a name and a shell. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
