# RHCE EX294 Mock Exam 1, Solved Step by Step (Original Tasks)

![RHCE EX294 Mock Exam 1, Solved Step by Step (Original Tasks)](img/thumbnail.jpg)

**Video:** https://youtu.be/7WFErJnBsmM

Four original RHCE EX294-style tasks, solved step by step and verified the way a grader would: run it again for changed=0, then check the result on each node. Task 1: inventory groups (a group of groups) and sudo by default in ansible.cfg. Task 2: a group and a user on one group of hosts. Task 3: a port per host with group_vars and host_vars, and a handler. Task 4: an Ansible Vault secret written to a file with owner root and mode 0600. Each task has an indicative time and one exam tip: the mistake that costs points. Challenge (task 5, with facts) and its solution in the demos repo.

This is an independent course. It is not affiliated with, sponsored by or endorsed by Red Hat. These are original practice tasks on a fictional setup, not real exam questions.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`app.yml`](app.yml)
- [`group_vars/db/vault.yml`](group_vars/db/vault.yml)
- [`group_vars/prod.yml`](group_vars/prod.yml)
- [`host_vars/node02.yml`](host_vars/node02.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`secret.yml`](secret.yml)
- [`users.yml`](users.yml)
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

RHCE EX294 Mock Exam 1: four original tasks, solved step by step. Right now, node zero one has no deploy user.

```console
$ ssh node01 id deploy
```

By the end it will, verified like a grader would. Plus one tiny YAML detail that costs points.

### The plan

Four original tasks, in exam style, each with a time. For each: solve, then verify. And one exam tip per task: the mistake that costs points.

You will need lessons one to fifteen. And the lab, with the user ops. And pause before each solution, to try it yourself.

**How we solve every task**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart LR
  R["<b>read</b><br/>the end state"] --> W["<b>write</b><br/>config or playbook"]
  W --> X["<b>run</b><br/>on the nodes"]
  X --> V["<b>verify</b><br/>run again: changed=0<br/>check each node"]
  classDef s fill:#0d2a4a,stroke:#58a6ff,color:#ffffff
  classDef v fill:#1f6f43,stroke:#3fb950,color:#ffffff
  class R,W,X s
  class V v
```

Each task describes an end state: how the systems must look. We read, write, run, and verify: run again for changed zero, then check each node.

### Task 1

Task one. Group app holds node zero one. Group db holds node zero two. Group prod holds both groups. Ansible logs in as ops, and uses sudo by default, with no dash b.

```
[defaults]
inventory = inventory.ini
remote_user = ops
interpreter_python = /usr/bin/python3

[privilege_escalation]
become = true
```

In ansible dot cfg: the inventory file, the login user ops, and the Python on the nodes. Then privilege escalation: become true. Every task now uses sudo.

```
[app]
node01

[db]
node02

[prod:children]
app
db
```

Two groups: app with node zero one, and db with node zero two. Colon children makes prod a group of groups: app plus db.

```console
$ ansible prod -m command -a 'id -un'
```

To verify sudo, we ask each prod host: which user runs our task?

- `prod`: the hosts: group prod
prod: the group of groups.

- `-m command`: run a program
Dash m command: run a program.

- `-a 'id -un'`: print the user name
Dash a: id dash u n, which prints the user name.

First, the groups, drawn as a tree.

```console
$ ansible-inventory --graph
```

Then the user, with no dash b on the command line.

```console
$ ansible prod -m command -a 'id -un'
```

Root on both: sudo by default. CHANGED only means command always reports a change.

Forget colon children, and app and db are read as two host names. So always check the tree, with ansible inventory dash dash graph.

### Task 2

Task two. On the app hosts only: a group called appadmins. And a user called deploy, a member of appadmins.

```
- name: Accounts for acme-app
  hosts: app
  gather_facts: false
  tasks:
    - name: Group appadmins
      ansible.builtin.group:
        name: appadmins
    - name: User deploy, in appadmins
      ansible.builtin.user:
        name: deploy
        groups: appadmins
```

The play targets app only. No become line: the config does it now. First the group, with the group module. Then the user, with groups set to appadmins.

We run it.

```console
$ ansible-playbook users.yml
```

Verify, step one: run it again. Nothing should change.

```console
$ ansible-playbook users.yml
```

Step two: check the node. Is deploy in appadmins?

```console
$ ssh node01 id deploy
```

And node zero two must not have the user.

```console
$ ssh node02 id deploy
```

No such user: node zero two was never touched.

groups replaces the other extra groups of a user. So when you add a group to an existing user, add append true.

So far: groups, and sudo by default. Users on the app hosts only, verified twice. Next: a port per host, then Vault. If this is helping, subscribe: more mock exams are coming.

### Task 3

Task three. On all prod hosts, write slash etc slash acme app dot conf, with the port. Eighty eighty, but eighty eighty-one on node zero two. When the file changes, a handler logs a restart.

The values live next to the inventory. head prints both files, each with its name.

```console
$ head group_vars/prod.yml host_vars/node02.yml
```

```
- name: Configure acme-app
  hosts: prod
  gather_facts: false
  tasks:
    - name: Write the port
      ansible.builtin.copy:
        dest: /etc/acme-app.conf
        content: "port={{ app_port }}\n"
      notify: Restart acme-app
```

The play runs on prod, both nodes. copy writes the file. The content takes app port from the variables. notify queues the handler, but only if the file changed.

```
  handlers:
    - name: Restart acme-app
      ansible.builtin.shell: echo restarted >> /tmp/acme-app-restarts.log
```

The lab has no real service. So our restart handler writes one line to a log.

We run it. Both files change, so the handler runs on both.

```console
$ ansible-playbook app.yml
```

Verify on node zero two: the port must be eighty eighty-one.

```console
$ ssh node02 cat /etc/acme-app.conf
```

Run it again. Nothing changes, so no handler runs.

```console
$ ansible-playbook app.yml
```

Last, the restart log on node zero one.

```console
$ ssh node01 cat /tmp/acme-app-restarts.log
```

One line: one change, one restart.

A value in the play's vars beats host vars. Node zero two would get eighty eighty. Put per-host values in host vars, and group values in group vars.

### Task 4

Task four. Encrypt group vars, db, vault dot yml, which holds db pass. The vault password goes in a file, in your home. On db hosts: slash etc slash acme app dot secret, owner root, mode zero six hundred.

```console
$ ansible-vault encrypt --vault-password-file ~/.vault-pass.txt group_vars/db/vault.yml
```

We encrypt with the tool from lesson fifteen.

- `encrypt`: encrypt a file, in place
ansible vault encrypt: encrypt a file, in place.

- `--vault-password-file ~/.vault-pass.txt`: the password, from this file
The password comes from our file.

- `group_vars/db/vault.yml`: the file to encrypt
And the file to encrypt.

First, the password file, with a throwaway lab value.

```console
$ echo lab-only-vault > ~/.vault-pass.txt
```

Now we encrypt.

```console
$ ansible-vault encrypt --vault-password-file ~/.vault-pass.txt group_vars/db/vault.yml
```

Verify: the first line is the vault header.

```console
$ head -1 group_vars/db/vault.yml
```

```
- name: The database secret
  hosts: db
  gather_facts: false
  tasks:
    - name: Write the secret file
      ansible.builtin.copy:
        dest: /etc/acme-app.secret
        content: "{{ db_pass }}\n"
        owner: root
        mode: "0600"
      no_log: true
```

The play runs on db only. copy writes db pass into the file. Ansible decrypts it in memory. Owner root, and mode zero six hundred, in quotes. no log true keeps the value out of the output.

We run it, with the password file.

```console
$ ansible-playbook secret.yml --vault-password-file ~/.vault-pass.txt
```

Run it again: changed zero.

```console
$ ansible-playbook secret.yml --vault-password-file ~/.vault-pass.txt
```

Then check the node: the mode and the owner.

```console
$ ssh node02 "sudo stat -c '%a %U' /etc/acme-app.secret"
```

Six hundred, owned by root. Task four is done.

The costly detail: mode six hundred, with no quotes and no leading zero, is a decimal number. In octal that is one one three zero. Wrong mode, task lost. So always quote it, with the leading zero.

### Recap

To recap: read, write, run, verify. Verify: a second run with changed zero, then each node. And the four tips: children, append, precedence, quoted mode. Challenge, task five: write each host's name and distribution, from facts, into slash etc slash acme app dot info. The solution is in the demo repository.

Four tasks, solved and verified like a grader. Next in this course: loops, conditionals and error handling. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ssh node01 id deploy
ansible prod -m command -a 'id -un'
ansible-inventory --graph
ansible-playbook users.yml
ssh node02 id deploy
head group_vars/prod.yml host_vars/node02.yml
ansible-playbook app.yml
ssh node02 cat /etc/acme-app.conf
ssh node01 cat /tmp/acme-app-restarts.log
ansible-vault encrypt --vault-password-file ~/.vault-pass.txt group_vars/db/vault.yml
echo lab-only-vault > ~/.vault-pass.txt
head -1 group_vars/db/vault.yml
ansible-playbook secret.yml --vault-password-file ~/.vault-pass.txt
ssh node02 "sudo stat -c '%a %U' /etc/acme-app.secret"
```

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
