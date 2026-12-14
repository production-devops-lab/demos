# Ansible Conditionals: Run a Task Only Where It Makes Sense (when)

![Ansible Conditionals: Run a Task Only Where It Makes Sense (when)](img/thumbnail.jpg)

**Video:** https://youtu.be/5c29YK8r1B0

How does Ansible run a task on some servers and skip it on others? Before every task, for every host, it asks one yes/no question: the condition in "when". In this lesson we build that picture step by step, a gate in front of every server, then prove it on a two-node lab: a condition on a variable (and why a "yes" in quotes needs the bool filter), a condition on a fact Ansible discovers by itself, and how to combine two conditions with AND and OR. By the end you can look at a playbook and its variables and predict, before running it, which tasks will run and which will be skipped. Next lesson: loops.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`cache.yml`](cache.yml)
- [`group_vars/all.yml`](group_vars/all.yml)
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
for n in node01 node02; do ssh $n "sudo rm -f /etc/acme-app.cache" >/dev/null 2>&1; done; true
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Here is a real situation. A control node, with one playbook. Two servers: node zero one runs the app, node zero two runs the database. The requirement: a cache file, but only on the servers that want it. Node zero two wants it. Node zero one does not. The playbook has one task: turn the cache on. Ansible sends the same task to both servers. But before the task reaches a server, it passes a gate. The gate asks one yes or no question, about that server. On node zero one, the answer is no. The gate stays closed, and the task is skipped. On node zero two, the answer is yes. The task goes through, writes the file, and reports changed. Same playbook, same task. The only difference is the answer, server by server. That question has a name: the condition. In the playbook, you write it after the keyword when.

### The plan

Today we build that gate for real, in a playbook. First a condition on a variable, then a condition on a fact. And finally, two conditions together.

You will need lesson twelve, on variables, and lesson thirteen, on facts. And the lab, with node zero one and node zero two. It starts with one command, and the files are in the demo repository.

### A condition on a variable

Now the real files. On the left, the code. On the right, the same two servers. First, the variable. In group vars, the file all gives every server acme cache, no. Node zero two also has its own file, in host vars, with yes. A host value wins over a group value. That default in group vars matters: a server with no value at all would stop the play with an error. Now the task, in cache dot yml. A normal copy task: it writes a small cache file. Then when, followed by the condition. when is already an expression, so no curly braces around the variable. Why the bool filter? In our files, yes and no are in quotes. For Ansible they are text, not true or false. The bool filter turns that text into a real true or false. Yes becomes true. No becomes false. Without it, newer ansible-core stops with an error. Older versions took any text, even no, as true. So we can predict, before running anything. Node zero one: false, skip. Node zero two: true, run. The second task only prints a message, so we can see where it runs. Its condition reads a fact, not a variable: the operating system family must be Red Hat. Double equals means: is it equal? Facts are not in our files. Ansible discovers them on each server, when the play starts. So which family are our servers? Let's ask one.

### A condition on a fact

```console
$ ansible node01 -m setup -a 'filter=ansible_os_family'
```

To know, we ask a server directly, with a one-line command.

- `ansible node01`: a one-off command, on node01 only
ansible node zero one: a one-off command, on node zero one only.

- `-m setup`: the module that gathers the facts
Dash m setup: the module that gathers the facts, as in lesson thirteen.

- `-a 'filter=ansible_os_family'`: keep only the OS family
Dash a, filter: keep only the operating system family.

We run it.

```console
$ ansible node01 -m setup -a 'filter=ansible_os_family'
```

Debian. Our lab servers run Ubuntu, from the Debian family. On the Red Hat servers of the exam, the answer would be Red Hat.

Back to our picture. Both servers give the same answer: Debian. Debian is not Red Hat, so the condition is false on both servers. Prediction: the second task is skipped everywhere. And notice: on node zero two, the first task runs and the second is skipped. Every task asks its own question.

Now we run the play.

```console
$ ansible-playbook cache.yml
```

Task one: node zero one says skipping, node zero two says changed: the file was written. As predicted. Task two: skipping on both servers, because neither is Red Hat. The picture was right.

### And, or

One last step: two conditions together, on node zero two. A, the cache is wanted: true. B, the server is Red Hat: false. Under when, a list of conditions means and: every item must be true. Here A is true, but B is false. So the gate stays closed, and the task is skipped. On a Red Hat server, like the exam ones, B is true too. Then the task runs. Back to our lab, where B is false. For or, write the conditions on one line, joined by the word or. Now one true condition is enough. So: a list means and, the word or means or. And in both cases, still no curly braces.

### Recap

To recap: for every task and every server, a gate with a condition decides: run, or skip. It reads variables and facts. Remember the bool filter for yes and no in quotes, and no curly braces in when. Challenge: run a task only on the servers of the db group. The solution is in the demo repository.

Now you can predict which tasks run, and where. Next question: how do you run one task on a whole list of items? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible node01 -m setup -a 'filter=ansible_os_family'
ansible-playbook cache.yml
```

## Challenge

Challenge: run a task only on the servers of the db group. The solution is in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
