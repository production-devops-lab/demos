# Ansible Error Handling: block, rescue and always

![Ansible Error Handling: block, rescue and always](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Ansible error handling, step by step: a config deploy that fails its own check, and still ends green, because rescue put the old config back. block groups the tasks, rescue runs only when one of them fails, always runs every time. We read ansible_failed_task in rescue, see what rescued=1 means in the play recap (failed=0: the host is not counted as failed), run the same play with a good value, and compare rescue with ignore_errors. Exam tips included. Challenge and solution in the demos repo.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`deploy.yml`](deploy.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`challenge-solution.yml`](challenge-solution.yml) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
ssh node01 "echo port=8080 | sudo tee /etc/acme-app.conf; sudo rm -f /etc/acme-app.conf.bak /srv/acme-deploy.log" >/dev/null 2>&1; true
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

```console
$ ansible-playbook deploy.yml -e new_port=80x0
```

Ansible error handling: block, rescue and always. We deploy a new config to acme app.

- `deploy.yml`: the playbook: back up, write, check
deploy dot yml backs up the config, writes a new one, and checks it.

- `-e new_port=80x0`: an extra variable, with a typo: 80x0
Dash e sets the new port, with a typo: eighty, x, zero.

We run it.

```console
$ ansible-playbook deploy.yml -e new_port=80x0
```

The check failed. Then Ansible put the old config back, logged the attempt, and the play ended without a failed host. That is block, rescue and always.

### The plan

Today: block, to group tasks that belong together. Rescue: it runs only when a task in the block fails. And always: it runs every time, failed or not.

You will need lessons eighteen and nineteen: conditionals and loops. And the lab: node zero one, in group app.

**How block, rescue and always run**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart LR
  B["<b>block</b><br/>tasks in order"] -- "a task fails" --> R["<b>rescue</b><br/>repair"]
  B -- "all ok" --> A["<b>always</b><br/>every time"]
  R --> A
  classDef s fill:#0d2a4a,stroke:#58a6ff,color:#ffffff
  classDef r fill:#6e2a2a,stroke:#f85149,color:#ffffff
  classDef v fill:#1f6f43,stroke:#3fb950,color:#ffffff
  class B s
  class R r
  class A v
```

The block runs its tasks in order. If one fails, the rest of the block is skipped, and rescue runs. Then always runs, in both cases.

### block

```
- name: Deploy the acme-app config
  hosts: app
  gather_facts: false
  vars:
    new_port: "8080"
  tasks:
    - name: Deploy, check, roll back if needed
      block:
```

A play on the app group, without facts. new port is a variable: eighty eighty by default. Dash e changes it. Then the tasks. One named task holds a block: the tasks inside belong together.

```
        - name: Back up the current config
          ansible.builtin.copy:
            src: /etc/acme-app.conf
            dest: /etc/acme-app.conf.bak
            remote_src: true
        - name: Write the new config
          ansible.builtin.copy:
            dest: /etc/acme-app.conf
            content: "port={{ new_port }}\n"
```

First, a backup of the current config, made on the node itself: remote source, true. Then the new config, with the new port.

```
        - name: Check the new config
          ansible.builtin.command: grep -Eq '^port=[0-9]+$' /etc/acme-app.conf
          changed_when: false
```

Then a check: the line must be port, equals, and digits only. Eighty x zero fails it. A check never changes anything.

### rescue and always

```
      rescue:
        - name: Put the old config back
          ansible.builtin.copy:
            src: /etc/acme-app.conf.bak
            dest: /etc/acme-app.conf
            remote_src: true
        - name: Say what failed
          ansible.builtin.debug:
            msg: "Rolled back: {{ ansible_failed_task.name }} failed"
```

Rescue runs only if a task in the block failed. It copies the backup over the broken config. And it says which task failed: ansible failed task, a variable that exists only in rescue.

```
      always:
        - name: Record the attempt
          ansible.builtin.lineinfile:
            path: /srv/acme-deploy.log
            line: "deploy port={{ new_port }}"
            create: true
            mode: "0644"
```

Always runs every time: after the block, or after rescue. It adds a line to a deploy log, so every attempt leaves a trace.

After the failed run, which port does node zero one have?

```console
$ ssh node01 cat /etc/acme-app.conf
```

The old one: the rollback worked. Now a good value, nine zero nine zero.

```console
$ ansible-playbook deploy.yml -e new_port=9090
```

The check passes, rescue does not run, always does. And the log has both attempts.

```console
$ ssh node01 cat /srv/acme-deploy.log
```

Back to the first recap. A task failed, and rescue handled it: rescued equals one. So the host is not counted as failed: failed equals zero, and the play goes on. If a task in rescue fails too, then the host fails.

Compare with ignore errors: it skips the error and goes on, but repairs nothing. Rescue reacts: it rolls back, and reports. Rule of thumb: if you can fix the error, use rescue.

Exam tips. rescue and always sit at the same indent as block. A when on the block applies to every task inside it. And read the recap: failed zero with rescued one is a success.

### Recap

To recap: block groups, rescue repairs, always records. Inside rescue, ansible failed task tells you what broke, and the recap shows rescued. Challenge: install a package that does not exist, and on failure write a note in a file. Solution in the demo repository.

Fail, repair, record: that is error handling. Next in this course: dynamic inventory and targeting. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook deploy.yml -e new_port=80x0
ssh node01 cat /etc/acme-app.conf
ansible-playbook deploy.yml -e new_port=9090
ssh node01 cat /srv/acme-deploy.log
```

## Challenge

Challenge: install a package that does not exist, and on failure write a note in a file. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
