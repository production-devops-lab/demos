# Ansible Dynamic Inventory and Targeting: Where the Server List Comes From

![Ansible Dynamic Inventory and Targeting: Where the Server List Comes From](img/thumbnail.jpg)

**Video:** https://youtu.be/KmW9ZPgjA2M

Servers come and go: how does Ansible know which ones exist today? A hand-written inventory file goes out of date the day a server is added or switched off. A dynamic inventory turns it around: at every run, Ansible asks the source of truth. We build one step by step, as a picture and as real code: a short Python script reads servers.json (our stand-in for a cloud account), skips stopped servers, groups the rest by role and adds a host variable. Then we prove it with ansible-inventory --graph, switch a server off and watch it disappear, target today's group with --limit, and see how inventory plugins do the same job for clouds. Challenge and solution in the demos repo. Next lesson: tags, import and include.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`inventory.py`](inventory.py)
- [`lab/up.sh`](lab/up.sh)
- [`servers-tomorrow.json`](servers-tomorrow.json)
- [`servers.json`](servers.json)
- [`site.yml`](site.yml)
- [`challenge-solution.py`](challenge-solution.py) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
chmod +x inventory.py
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Until now, our inventory was a file, written by hand: node zero one in app, node zero two in db. But real servers change. Today, a new app server starts: node zero three. Tomorrow, node zero two is switched off. Now the file is wrong twice. It misses node zero three, and it still lists node zero two. Someone has to remember to fix it. A dynamic inventory turns this around. There is no list to maintain: at every run, Ansible asks the source of truth which servers exist. The source can be a cloud account, a virtualization platform, or a simple database of servers. And the answer is always today's list.

### The plan

Today we build a dynamic inventory: a short script. We switch a server off, and watch the list change by itself. Then we target today's groups, and see how plugins do the same job.

You will need lesson four: ansible-inventory with dash i and graph, and limit. And the lab, with node zero one and node zero two. The files are in the demo repository.

### Build one

In our lab, the source of truth is a small file: servers dot json. It stands in for a cloud account: one entry per server, with its role, its environment and its state. node zero three is in there too, but it is stopped. The inventory is now a short Python script. Ansible runs it, and reads what it prints. That first line makes it a program you can run. First, it reads the list of servers from the source. It starts the answer with a special key, underscore meta, that will hold the variables of each host. Then, for every server: if it is not running, skip it. node zero three is left out. Otherwise, put it in the group named after its role. node zero one goes to app, node zero two goes to db. And give it a host variable: its environment. Host variables travel inside underscore meta. Finally, print it all as JSON when Ansible asks for the full list, with dash dash list.

### Prove it

```console
$ ./inventory.py --list
```

First, we run the script ourselves, exactly as Ansible will.

- `./inventory.py`: the script in this folder: it is executable
Dot slash inventory dot py: the script in this folder. It runs because it is executable.

- `--list`: Ansible's question: the whole inventory
Dash dash list: the question Ansible asks. Give me the whole inventory.

We run it.

```console
$ ./inventory.py --list
```

One line of JSON: groups app and db, and underscore meta with the env of each host. node zero three is not there: it is stopped. Now we ask Ansible.

```console
$ ansible-inventory -i inventory.py --graph
```

As in lesson four, but dash i now points to the script. The same tree, built from the data. Now we simulate tomorrow: node zero two switched off.

```console
$ cp servers-tomorrow.json servers.json
```

We did not touch the inventory. We just ask again.

```console
$ ansible-inventory -i inventory.py --graph
```

node zero two is gone, and so is the db group. The list followed the source, by itself.

### Targeting

Back to the picture, after the switch-off. The app group has node zero one. The db group is empty today. Nobody wrote these groups: they come from the data. So a group name always means whatever is in it today. Dash dash limit narrows a run to a group, or a host, as in lesson four. Limit app means: today's app servers. Our script is the simplest kind of dynamic inventory. Today, most sources come as inventory plugins. A plugin is configured by a small YAML file that names it. Cloud collections ship their own, like the one for Amazon EC2. ansible-core ships a few, including the one that runs scripts. Script or plugin, the idea never changes: ask the source of truth at every run, and get back groups and host variables.

We run a playbook for all hosts, limited to app.

```console
$ ansible-playbook -i inventory.py site.yml --limit app
```

Today that is only node zero one. And env, prod, is the host variable that came from the script.

### Recap

To recap: a dynamic inventory asks the source of truth at every run, so the list is never out of date. A script inventory must be executable, and print JSON for dash dash list: groups, and host variables in underscore meta. Groups come from the data, so a limit always targets today's servers. Challenge: extend the script so every server is also in a group named after its environment. Solution in the demo repository.

Your inventory now follows reality, by itself. Next question: how do you run only part of a playbook? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
./inventory.py --list
ansible-inventory -i inventory.py --graph
cp servers-tomorrow.json servers.json
ansible-playbook -i inventory.py site.yml --limit app
```

## Challenge

Challenge: extend the script so every server is also in a group named after its environment. Solution in the demo repository.

When you have tried: [`challenge-solution.py`](challenge-solution.py).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
