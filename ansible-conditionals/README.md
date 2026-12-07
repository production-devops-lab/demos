# Ansible Conditionals: when, failed_when and changed_when

![Ansible Conditionals: when, failed_when and changed_when](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Ansible conditionals, step by step: a read-only check that says "changed" on one node and "failed" on the other, fixed with three keywords. when runs a task only where a variable, a fact or a registered result says so: several conditions as a list (all must be true), "or" in one line, "is defined" and the bool filter. changed_when stops a read-only command from reporting a change; failed_when decides what a real failure is (grep: 1 means "not found", 2 means an error), and we prove it still catches a missing file. Plus the exam tips: no curly braces in when, and always "| bool" on a yes/no string. Challenge and solution in the demos repo.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`cache.yml`](cache.yml)
- [`check-naive.yml`](check-naive.yml)
- [`check.yml`](check.yml)
- [`host_vars/node02.yml`](host_vars/node02.yml)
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
ssh node01 "echo port=8080 | sudo tee /etc/acme-app.conf; sudo rm -f /etc/acme-app.cache" >/dev/null
ssh node02 "echo mode=standby | sudo tee /etc/acme-app.conf; sudo rm -f /etc/acme-app.cache" >/dev/null
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Ansible conditionals: when, failed when and changed when. This playbook only reads a file, with grep.

```console
$ ansible-playbook check-naive.yml
```

Yet node zero one says changed, and node zero two says failed. Both are wrong. By the end, this check tells the truth, and fixes node zero two.

### The plan

When: run a task only on the hosts where a condition is true. Conditions on variables, on facts, and on the result of an earlier task. Then changed when and failed when: we decide what counts as changed, and what counts as failed.

You will need lessons twelve to fourteen: variables, facts and register. And the lab: node zero one in group app, node zero two in group db.

**How when works**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 400}}}%%
flowchart LR
  T["<b>task</b><br/>with when:"] --> C{"<b>condition</b><br/>for this host"}
  C -- true --> R["<b>run</b><br/>ok / changed"]
  C -- false --> S["<b>skip</b><br/>skipping"]
  classDef s fill:#0d2a4a,stroke:#58a6ff,color:#ffffff
  classDef v fill:#1f6f43,stroke:#3fb950,color:#ffffff
  classDef k fill:#3a3a3a,stroke:#8b949e,color:#ffffff
  class T,C s
  class R v
  class S k
```

when is checked once per host. Where the condition is true, the task runs. Where it is false, the task is skipped, and the output says skipping.

### when

```
- name: Optional cache for acme-app
  hosts: prod
  tasks:
    - name: Turn the cache on
      ansible.builtin.copy:
        dest: /etc/acme-app.cache
        content: "cache=on\n"
      when:
        - acme_cache is defined
        - acme_cache | bool
```

A play on all prod hosts. It gathers facts, which we need in task two. This task writes a cache file for acme app. when takes a list. Every item must be true: the variable acme cache must exist, and must be true. is defined is a test. It avoids an error on hosts that do not have the variable at all. And the bool filter turns the text yes into a real true.

```
- name: RHEL family only
  ansible.builtin.debug:
    msg: "here dnf would install acme-cache"
  when: ansible_facts['os_family'] == "RedHat"
```

The second task only prints a message, so we can see where it runs. The condition reads a fact: the OS family must be Red Hat. No curly braces: when is already a Jinja expression.

Only node zero two has the variable, in its host vars file.

```console
$ cat host_vars/node02.yml
```

Now we run the play.

```console
$ ansible-playbook cache.yml
```

Task one skips node zero one, where the variable is missing, and runs on node zero two. Task two skips both nodes.

```console
$ ansible node01 -m setup -a 'filter=ansible_os_family'
```

Why? We ask node zero one for one fact, with an ad hoc command.

- `node01`: the host to ask
node zero one: the host to ask.

- `-m setup`: the module that gathers facts
Dash m setup: the module that gathers facts.

- `-a 'filter=ansible_os_family'`: keep only this fact
Dash a filter: keep only the OS family.

We run it.

```console
$ ansible node01 -m setup -a 'filter=ansible_os_family'
```

Debian. Our lab nodes run Ubuntu, so the Red Hat test is false. On the RHEL nodes of the exam, it is true.

A list under when means and: every line must be true. For or, write one line: a or b. If you mix and with or, use parentheses. And for not: is not defined, or the word not in front.

No curly braces in when: it is already Jinja. Ansible warns about them. A text value like no is not false. Older Ansible treats the text no as true. Newer versions stop the play: conditionals must have a boolean result. Always add bool.

So far: when is checked per host. The task runs, or it is skipped. Conditions on variables and on facts. Next: we fix the check that lied. If this is helping, subscribe: the whole RHCE course is coming.

### changed_when and failed_when

grep dash q prints nothing. It answers with its exit code. Zero: found. One: not found. That is an answer, not an error. Two: a real error, like a missing file. But Ansible calls any code other than zero a failure, and command always reports changed.

```
- name: Is acme-app configured?
  hosts: prod
  gather_facts: false
  tasks:
    - name: Look for the port line
      ansible.builtin.command: grep -q '^port=' /etc/acme-app.conf
      register: port_line
      changed_when: false
      failed_when: port_line.rc > 1
```

The same play as before, on prod, without facts. The same grep. register keeps its result, with the exit code in rc. changed when false: a check only reads. It never reports changed. failed when: only an exit code above one is a failure. One means not found, and that is fine.

```
- name: Add the port line where it is missing
  ansible.builtin.shell: echo 'port=8080' >> /etc/acme-app.conf
  when: port_line.rc == 1
```

This shell command appends a line. On its own, every run would add it again. So when guards it: it runs only where the check said not found.

We run the fixed playbook.

```console
$ ansible-playbook check.yml
```

The check says ok on both nodes. The line is added on node zero two only. Now run it again.

```console
$ ansible-playbook check.yml
```

Nothing to do, so changed zero, and node zero two keeps one port line.

```console
$ ssh node02 cat /etc/acme-app.conf
```

A good failed when must still catch a real problem. We move the file away on node zero one.

```console
$ ssh node01 sudo mv /etc/acme-app.conf /tmp/
```

And we run the check on node zero one only.

```console
$ ansible-playbook check.yml --limit node01
```

Exit code two: a real failure, as it should be. We put the file back.

```console
$ ssh node01 sudo mv /tmp/acme-app.conf /etc/
```

command and shell always say changed. On a check, add changed when false. A list under failed when is and: the task fails only if all are true. To fail on either of two conditions, write one line with or. And where a module already does the job, like line in file, prefer the module.

### Recap

To recap: when is checked per host. A list means and; or goes in one line. Use is defined, bool, facts, and registered results. changed when and failed when make the output tell the truth. Challenge: check with id whether the user deploy exists, and log the hosts without it. The check never says changed or failed. Solution in the demo repository.

when, changed when and failed when: your playbook now tells the truth. Next in this course: loops. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook check-naive.yml
cat host_vars/node02.yml
ansible-playbook cache.yml
ansible node01 -m setup -a 'filter=ansible_os_family'
ansible-playbook check.yml
ssh node02 cat /etc/acme-app.conf
ssh node01 sudo mv /etc/acme-app.conf /tmp/
ansible-playbook check.yml --limit node01
ssh node01 sudo mv /tmp/acme-app.conf /etc/
```

## Challenge

Challenge: check with id whether the user deploy exists, and log the hosts without it. The check never says changed or failed. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
