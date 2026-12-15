# Ansible Error Handling: until, block, rescue and always

![Ansible Error Handling: until, block, rescue and always](img/thumbnail.jpg)

**Video:** https://youtu.be/vWseUHIMmkk

A task failed: now what? Ansible error handling, built step by step as a picture. By default a failed task takes that server out of the play. If the failure is temporary, try again: until, retries and delay wait for acme-app to be ready (FAILED - RETRYING is not an error yet). If something really broke, repair it: block groups the deploy, rescue rolls back the config (ansible_failed_task tells you what broke), always records every attempt. Then we read the recap (rescued=1 with failed=0 is a success) and compare rescue with ignore_errors. Exam tips included. Challenge and solution in the demos repo.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`deploy.yml`](deploy.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`wait.yml`](wait.yml)
- [`challenge-solution.yml`](challenge-solution.yml) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
ssh node01 "echo port=8080 | sudo tee /etc/acme-app.conf; sudo rm -f /etc/acme-app.conf.bak /srv/acme-deploy.log /tmp/ready" >/dev/null 2>&1; true
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

A play runs three tasks, on two servers. On node zero two, everything goes fine: three times ok. On node zero one, the second task fails. From that moment, node zero one is out: its remaining tasks do not run. That is the default. The other servers go on, and the recap counts node zero one as failed. So what can you do? It depends on why the task failed. If the failure is temporary, like a service that is still starting, you try again. That is until. If something really broke, you repair it, and you say so. That is block, rescue and always.

### The plan

Today: first, how to try again, with until. Then, how to repair, with block, rescue and always. And how to read the recap afterwards.

You will need lessons eighteen and nineteen: conditionals and loops. And the lab, with node zero one in group app. The files are in the demo repository.

### Try again: until

First answer: try again. Our stand-in for acme app needs about seven seconds before it is ready. The first task starts it in the background, and moves on at once. The greater-than dash only folds a long command over two lines. The second task checks for the ready file. test dash f exits with zero when the file is there. register keeps the result. until: the task is finished only when this condition is true. If it is false, Ansible waits delay seconds, and tries again: up to retries more times. Try one: not ready yet. Ansible prints failed, retrying. That is not an error yet. Three seconds later, try two. Still not ready. Try three: the file is there. The condition is true, and the task is ok. Only if the last try is still false does the task fail. And changed when false: waiting changes nothing.

We run it.

```console
$ ansible-playbook wait.yml
```

Failed, retrying, and then ok: the task waited until acme app was ready. Exactly the picture.

### Repair: block and rescue

Second answer: repair. A real case: deploy a new config for acme app, check it, and if the check fails, put the old one back. The play takes the new port from a variable: new port, eighty eighty by default. block groups tasks that belong together. Here: back up the current config, write the new one, then check it. The check: the line must be port, equals, and digits only. A typo like eighty x zero fails it. rescue runs only if a task in the block failed. Here, it copies the backup over the broken config. And it says which task failed: ansible failed task exists only inside rescue. always runs every time: after the block, or after rescue. It adds a line to a deploy log. So, with a typo: back up, write, the check fails, rescue restores, and always records. With a good value: the block succeeds, rescue is skipped, and always still records.

```console
$ ansible-playbook deploy.yml -e new_port=80x0
```

Now we try it, on purpose, with a typo.

- `deploy.yml`: the playbook: back up, write, check
deploy dot yml: back up, write, and check.

- `-e new_port=80x0`: an extra variable, with a typo: 80x0
Dash e sets the new port, with a typo: eighty, x, zero.

We run it.

```console
$ ansible-playbook deploy.yml -e new_port=80x0
```

The check failed, rescue put the old config back, always logged the attempt. Which port does node zero one have now?

```console
$ ssh node01 cat /etc/acme-app.conf
```

The old one: the rollback worked. Now a good value, nine zero nine zero.

```console
$ ansible-playbook deploy.yml -e new_port=9090
```

The check passes, rescue is skipped, always runs. And the log keeps both attempts.

```console
$ ssh node01 cat /srv/acme-deploy.log
```

### Read the recap

Back to the first recap. A task failed, and rescue handled it: rescued, one. So the host is not counted as failed. failed is zero, and the play goes on. But if a task inside rescue fails too, then the host fails. Compare with ignore errors. Ansible notes the error, and goes on, but nothing is repaired. The recap counts it as ignored. Rescue reacts: it rolls back, and reports. Rule of thumb: temporary, try again with until. Broken, repair with rescue. Ignore errors only when the failure truly does not matter.

### Recap

To recap: until, retries and delay try again until the condition is true. To wait for a port or a file, the wait for module is built for it. block groups, rescue repairs, always records. rescue and always sit at the same indent as block. In the recap, failed zero with rescued one is a success. Challenge: install a package that does not exist, and on failure write a note in a file. Solution in the demo repository.

Now a failure is something you plan for. Next question: where does the list of servers come from? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook wait.yml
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
