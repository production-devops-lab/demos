# Your First Ansible Playbook: Write the Steps Once, Run Them Everywhere, Explained Simply

![Your First Ansible Playbook: Write the Steps Once, Run Them Everywhere, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you write the steps once, and run them on every server? With a playbook. We turn two ad hoc lines from lesson 8 into a file: a play (a name, the servers, become) and a list of tasks, each with a name, a module and its options. We check the file with --syntax-check, run it with ansible-playbook, read every part of the output (PLAY, the automatic Gathering Facts task, TASK, ok and changed, PLAY RECAP), and see what a failed task looks like, and how to read it. Lesson 10 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`acme-app.yml`](acme-app.yml)
- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`oops.yml`](oops.yml)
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

How do you write the steps once, and run them on every server? In lesson eight we typed ad hoc lines. Fine once, but they only live in your terminal history. The request: on every web server, a folder for acme app, with a welcome file inside. Two steps, so two ad hoc lines. A playbook writes the same steps into a file. It starts with three dashes, then a play: a name, and hosts, the servers. Here, web. become true: the whole play runs as root. It is the dash b of lesson eight, written once. Then tasks: a list, run in order. Each task starts with a name, which you will see in the output. The first ad hoc line becomes the first task: the file module, then its options, path and state, one per line. The second line becomes the second task, with the copy module, the content and the destination. Same modules, same options, now in a file.

### The plan

First we check the file, then we run it. Then we read every line of the output. And we see a task that fails, and how to read the error.

You will need lesson four, on YAML. And lesson eight, on ad hoc commands.

### Run it

```console
$ ansible-playbook --syntax-check acme-app.yml
```

Before running a playbook, check it. It costs one second.

- `ansible-playbook`: the command that runs playbooks
ansible playbook: the command that runs playbooks.

- `--syntax-check`: only read the file: no server is touched
Dash dash syntax check: only read and check the file. No server is touched.

- `acme-app.yml`: the playbook
And the playbook file.

First the check.

```console
$ ansible-playbook --syntax-check acme-app.yml
```

Only the file name: no mistake. Now the same command, without the option: it runs.

```console
$ ansible-playbook acme-app.yml
```

Both tasks changed something, on both servers. Is the file there?

```console
$ ansible web -a 'cat /opt/acme-app/welcome.txt'
```

There it is, on both servers. Now, let's read that output, line by line.

### Read the output

The output always has the same shape. At the top, PLAY, and the name we gave the play. Then a task we never wrote: Gathering Facts. Ansible runs it first, to learn about each server. More in lesson sixteen. Then each TASK, with the name we wrote, and one line per server: ok in green, or changed in yellow. At the end, the PLAY RECAP: one line per server, with the totals. ok equals three: three tasks ran, facts included. changed equals two: two of them changed something.

### When a task fails

oops dot yml prepares a second app, acme api, with the same two tasks. But someone forgot the become line.

```console
$ ansible-playbook oops.yml
```

Red. The error names the task, the file and the line, then the reason: permission denied. The second task never ran: after a failure, Ansible stops working on that server.

Every failure answers the same questions. Where: the task name, the file, and the line. Why: the message. Here, permission denied on slash opt: without become, ops cannot create it. What is left: the next tasks did not run on that server. Other servers go on, if they can. And the recap counts it: failed equals one. The command also ends with a non zero exit code, so a script can see it. The fix is the line we removed: become true. Fix the file, and run it again.

### Recap

To recap: a play has a name, the hosts, become, and a list of tasks. Check the file with syntax check, then run it with ansible playbook. Read the output from play, to tasks, to the recap. When it is red, read where and why. Challenge: add a third task that creates the user acme on both servers. Hint: ansible doc user. Solution in the demo repository.

Your steps now live in a file. Next: what happens when you run it again, and why that is safe. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook --syntax-check acme-app.yml
ansible-playbook acme-app.yml
ansible web -a 'cat /opt/acme-app/welcome.txt'
ansible-playbook oops.yml
```

## Challenge

Challenge: add a third task that creates the user acme on both servers. Hint: ansible doc user. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
