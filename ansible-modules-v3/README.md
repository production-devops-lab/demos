# Ansible Modules and ansible-doc: Find Any Module and Its Options Offline, Explained Simply

![Ansible Modules and ansible-doc: Find Any Module and Its Options Offline, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you find the right module, and its options, with no internet? Every module has a full name in three parts (namespace, collection, module: ansible.builtin.group), and ansible-core ships about seventy of them. Then three steps that work anywhere, the exam included: find the module with ansible-doc -l and grep, read its page (red options are required, default means you can leave it out, choices are the only valid values), and copy the EXAMPLES section. We finish by creating a group on two servers with the module we just found. Lesson 9 of "Ansible from Zero to RHCE (EX294)".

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
rm -rf ~/.ansible/cp ~/.ansible.cfg
ansible-doc() { ANSIBLE_FORCE_COLOR=1 command ansible-doc "$@" | cat; }
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How do you find the right module, and its options, with no internet? In the exam, that is exactly the situation. The request: a group called appadmins, on every server. Three questions: which module, which options, and what does a task look like? First, a module has a full name, in three parts, separated by dots. The namespace: who publishes it. The collection: a package of modules. And the module itself: here, group. ansible dot builtin ships with Ansible itself: about seventy modules, always there. Other collections are installed separately. You can type just group, and Ansible finds ansible dot builtin dot group. In playbooks, write the full name: then nobody has to guess which module runs.

### The plan

We find the module. We read its page, and see which options matter. Then we copy an example, and use it on both servers.

You will need lesson eight, on ad hoc commands. And a pipe into grep, from the Linux basics.

### Find it

```console
$ ansible-doc -l ansible.builtin | grep group
```

ansible-doc reads the documentation installed with Ansible: no internet needed.

- `ansible-doc`: the documentation, installed with Ansible
ansible doc: the documentation, installed together with Ansible.

- `-l ansible.builtin`: list the modules of one collection
Dash l, ansible dot builtin: list every module of that collection, with one line each.

- `| grep group`: keep only the lines about group
Pipe into grep group: keep only the lines that mention group.

One keyword, and we search.

```console
$ ansible-doc -l ansible.builtin | grep group
```

Two modules. group, add or remove groups: that is ours. group by is something else, for later.

### Read it

ansible doc, then the module name, shows its page. At the top: the full name, and what the module does. Then the options. In the terminal, a required option is printed in red. For group, only one is red: name. state has a default: present. Leave it out, and that is what you get. So a group is created unless you say absent. And choices are the only values allowed: absent or present. Anything else is an error. Further down, the examples: real tasks, ready to copy. This is the fastest way to write a task you have never written. And at the end, the return values: what the module reports back. We will use them in lesson seventeen.

```console
$ ansible-doc group | grep -A4 EXAMPLES
```

The page is long. grep takes us straight to the part we want.

- `ansible-doc group`: the full page of one module
ansible doc group: the full page of the group module.

- `grep -A4 EXAMPLES`: the EXAMPLES line, and the 4 lines After it
grep, dash capital A four, EXAMPLES: the line that says examples, and the four lines after it.

First, the name option.

```console
$ ansible-doc group | grep -A1 'Name of the group'
```

In red: required. Now state.

```console
$ ansible-doc group | grep -A3 'Whether the group should be present'
```

Two choices, and the default is present. Now the examples.

```console
$ ansible-doc group | grep -A4 EXAMPLES
```

A complete task: the full module name, name, and state. That is our answer.

### Use it

Now the request, with the full name of the module. state is present by default, so name is enough.

```console
$ ansible web -b -m ansible.builtin.group -a name=appadmins | grep '=>'
```

Changed, on both servers. Is the group really there?

```console
$ ansible web -a 'getent group appadmins'
```

There it is, on both servers. Found, read, and used, without leaving the terminal.

### Find, read, copy

So, three steps. Find: list the modules, and grep for one keyword. Read: the page of the module. Red options are required, defaults can be left out, choices are the only valid values. Copy: take an example, and change the values. These three steps work in the exam, with no internet, and on any server where Ansible is installed.

### Recap

To recap: a module's full name has three parts, like ansible dot builtin dot group. ansible doc dash l to find a module, and ansible doc with its name to read the page. Red means required, a default can be left out, and the examples are ready to copy. Challenge: using only ansible doc, find the module that sets the hostname of a server, and its required option. Solution in the demo repository.

Now you can find any module, and its options, offline. Next: we put tasks into a file, and run them on every server with one command. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-doc -l ansible.builtin | grep group
ansible-doc group | grep -A4 EXAMPLES
ansible-doc group | grep -A1 'Name of the group'
ansible-doc group | grep -A3 'Whether the group should be present'
ansible web -b -m ansible.builtin.group -a name=appadmins | grep '=>'
ansible web -a 'getent group appadmins'
```

## Challenge

Challenge: using only ansible doc, find the module that sets the hostname of a server, and its required option. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
