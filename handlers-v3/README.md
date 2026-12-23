# Ansible Handlers: Restart a Service Only When Its Config Changed, Explained Simply

![Ansible Handlers: Restart a Service Only When Its Config Changed, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you restart a service only when its configuration really changed? With a handler: a task that runs only when another task notifies it. We watch two notifies give one single restart at the end of the play, a second run give no restart at all, a change by hand on one server give a restart on that server only, and then the trap: a task that fails after the change, so the restart never happens, and --force-handlers to avoid it. Lesson 13 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`fail.yml`](fail.yml)
- [`handlers.yml`](handlers.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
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

How do you restart a service only when its configuration really changed? Restart it on every run, and you get downtime for nothing. Never restart it, and the new config is never loaded. Here is the task that writes the config of acme app. We add notify, with a name. It means: if I changed something, call this handler. The handler is in its own section, handlers. It is a task like the others, but it runs only when notified. Its name must match. A second task, the banner, notifies the same handler. Handlers run at the end of the play, once, even if notified twice. And only on the servers where something changed.

### The plan

Two notifies, and one restart. A second run, and a change on one server only. And the trap: a task that fails after the change.

You will need lesson ten, on plays and tasks. And lesson eleven: changed only when something was different. And two Linux basics: tail, and tee, which writes what it reads into a file.

### In the terminal

Our lab servers have no systemd, so the handler writes one line to a log at each restart. First run.

```console
$ ansible-playbook handlers.yml
```

Both tasks changed, both notified. The handler ran once per server, at the end. How many restarts on node zero one?

```console
$ ssh node01 cat /srv/acme-app-restarts.log
```

One line: one restart. Now run it again.

```console
$ ansible-playbook handlers.yml | tail -4
```

Nothing changed, so nothing was notified. Now someone edits the config on node zero one, by hand.

```console
$ ssh node01 'echo port=9090 | sudo tee /etc/acme-app.conf'
```

And the playbook again.

```console
$ ansible-playbook handlers.yml
```

The config is put back on node zero one, and only node zero one is restarted. node zero two is left alone.

### The trap

Now the trap. The first task changes the config, and notifies the handler. The next task fails. On that server, the play stops. And handlers run at the end of the play, which that server never reaches. New config on disk, old config still running. Worse: on the next run the config is already right, so nobody notifies again. The fix: dash dash force handlers, or force handlers true in the play.

```console
$ ansible-playbook fail.yml --force-handlers
```

fail.yml changes the config, then runs a check that fails.

- `ansible-playbook fail.yml`: change the config, then a task that fails
ansible playbook fail dot yml: it changes the config, then a check fails.

- `--force-handlers`: run the notified handlers even after a failure
Dash dash force handlers: run the notified handlers, even after a failure.

With force handlers.

```console
$ ansible-playbook fail.yml --force-handlers
```

The check failed, and the handler still ran. The new config is loaded.

### Recap

To recap: notify calls a handler with the same name. Handlers run at the end of the play, once, and only where something changed. A failed task loses the restart, unless you use force handlers. Challenge: make the banner task notify a second handler, called reload banner, and watch both run. Solution in the demo repository.

Now your services restart only when they must. Next: see exactly what a playbook would change, before it changes anything. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook handlers.yml
ssh node01 cat /srv/acme-app-restarts.log
ansible-playbook handlers.yml | tail -4
ssh node01 'echo port=9090 | sudo tee /etc/acme-app.conf'
ansible-playbook fail.yml --force-handlers
```

## Challenge

Challenge: make the banner task notify a second handler, called reload banner, and watch both run. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
