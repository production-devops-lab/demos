# Run It Twice: Ansible Idempotency Explained Simply (and the Tasks That Break It)

![Run It Twice: Ansible Idempotency Explained Simply (and the Tasks That Break It)](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Why is it safe to run a playbook again? Because each task checks the server first and acts only if something is different: that is idempotency. We run the playbook of lesson 10 three times (changed=2, then changed=0, then, after someone deletes a file by hand on one server, only that file is written back), see why command and shell break the rule (mkdir works once, then fails with File exists), fix it with a real module or with creates, and use the run-twice test on our own playbooks. Lesson 11 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`acme-app.yml`](acme-app.yml)
- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`mkdir-fixed.yml`](mkdir-fixed.yml)
- [`mkdir.yml`](mkdir.yml)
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

Why is it safe to run a playbook again? Imagine: the playbook from lesson ten ran last week. Today, nobody is sure every server is still right. So you run it again. Each task first checks the server, and acts only if something is different. First run, on fresh servers: the folder and the file are created. changed equals two, on each server. Second run, nothing is different: all green, changed equals zero. Nothing was touched. Now someone deletes the welcome file on node zero two, by hand. That is drift, from lesson two. Third run: node zero one, nothing to do. node zero two: only the missing file is written back. That is idempotency: run it once or ten times, you get the same result. Only what is wrong gets fixed.

### The plan

We run the same playbook three times, with drift in the middle. Then a task that breaks the rule. And two ways to fix it.

You will need lesson ten: the playbook, and the play recap. And tail, to keep only the last lines of an output.

### Three runs

```console
$ ansible-playbook acme-app.yml | tail -4
```

We only need the totals, so we keep the last lines.

- `ansible-playbook acme-app.yml`: the playbook of lesson 10
ansible playbook, acme app dot yml: the playbook of lesson ten.

- `| tail -4`: keep the last 4 lines: the PLAY RECAP
Pipe into tail dash four: keep the last four lines, the play recap.

Fresh servers, first run.

```console
$ ansible-playbook acme-app.yml | tail -4
```

changed equals two. The same command, again.

```console
$ ansible-playbook acme-app.yml | tail -4
```

changed equals zero. Now the drift: we delete the file on node zero two, by hand.

```console
$ ssh node02 sudo rm /opt/acme-app/welcome.txt
```

And the third run, this time with the full output.

```console
$ ansible-playbook acme-app.yml
```

The folder: ok everywhere. The file: changed on node zero two only. Exactly what was wrong, and nothing else.

### When it breaks

Not every task is idempotent. The command and shell modules do not know which state you want: they just run the command, every time. Here, a task runs mkdir, to create a data folder. The first run works: changed. The second run fails: file exists. The command ran again, on a folder that was already there. Fix one, the best: use a module that knows the state. The file module, with state directory, from lesson ten. Fix two, when no module exists: creates. If that path already exists, Ansible skips the command.

mkdir dot yml, first run.

```console
$ ansible-playbook mkdir.yml | tail -4
```

It worked. Again, this time with the full output.

```console
$ ansible-playbook mkdir.yml
```

Failed: file exists. Now the version with creates.

```console
$ ansible-playbook mkdir-fixed.yml | tail -4
```

The folder exists, so the command is skipped: ok, and changed equals zero.

### The run-twice test

This gives you a simple test, for every playbook you write. Run it once: it should work. Run it again, right away. A good playbook says changed equals zero the second time. Not zero? Find the task that changed again, and fix it, with a module or with creates. In the exam, graders run your playbooks on fresh systems too.

### Recap

To recap: each task checks first, and acts only if something is different. command and shell always run: use a module, or creates. And the test: the second run must say changed equals zero. Challenge: make mkdir dot yml idempotent with the file module, and run it twice. Solution in the demo repository.

Now you can run a playbook as often as you like. Next: different jobs for different groups, in one file. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook acme-app.yml | tail -4
ssh node02 sudo rm /opt/acme-app/welcome.txt
ansible-playbook acme-app.yml
ansible-playbook mkdir.yml | tail -4
ansible-playbook mkdir.yml
ansible-playbook mkdir-fixed.yml | tail -4
```

## Challenge

Challenge: make mkdir dot yml idempotent with the file module, and run it twice. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
