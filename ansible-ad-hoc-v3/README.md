# Ansible Ad Hoc Commands: Change Many Servers With One Line, Explained Simply

![Ansible Ad Hoc Commands: Change Many Servers With One Line, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How do you change many servers with one line? With an ad hoc command: ansible, a pattern (which servers), -m and a module (which tool), -a and its arguments, and -b to become root. We build the line piece by piece, see why the default command module prints a redirection as plain text while the shell module runs it, write /etc/motd on two servers with the copy module (FAILED without -b, CHANGED, then SUCCESS: nothing to do), preview a change with --check, and decide when a one-liner is enough and when you need a playbook. Lesson 8 of "Ansible from Zero to RHCE (EX294)".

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
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How do you change many servers with one line? Imagine the request: a message of the day on every web server, now. A playbook would work. But for one quick change, there is a faster way: an ad hoc command, typed in the terminal. It starts with ansible, the tool. Then a pattern, which says which servers. Here, the group web, from the inventory: node zero one and node zero two. Then dash m, and a module: the tool that does the job. The copy module writes a file. Then dash a, and the arguments of the module, in quotes. Here: the destination, and the content of the file. Writing in slash etc needs root. So we add dash b: become, through sudo, for this command only. Enter, and Ansible runs it on every server of the group, at the same time. One line, two servers, the same result.

### The plan

First, the default module, and its trap. Then the request: the message of the day, on both servers. And when one line is enough, and when it is not.

You will need lesson three: modules describe a state. And lesson six, on inventory patterns. And one Linux basic: a pipe into grep, to keep only the lines you want.

### command or shell

Without dash m, Ansible uses the command module. It starts the program directly, with no shell in between. So shell features do not work. A redirection, a pipe, a star, a dollar variable: command passes them as plain text. Here: echo hello, greater than, a file. command prints the whole line, greater than included, and writes no file. The shell module runs the line through slash bin slash sh. So the redirection works, on each server. The rule: command by default, shell only when you need the shell. And when a module exists for the job, use the module.

```console
$ ansible web -b -a whoami
```

First, the default module and dash b, on both web servers.

- `ansible web`: a one-off task, on the group web
ansible web: a one-off task, on the servers of the group web.

- `-b`: become root, for this command only
Dash b: become root, through sudo, for this command only.

- `-a whoami`: no -m: the command module runs whoami
Dash a whoami: no dash m, so the command module runs whoami.

### In the terminal

First without dash b. Who are we on the servers?

```console
$ ansible web -a whoami
```

ops: this folder's ansible.cfg does not turn become on. Now with dash b.

```console
$ ansible web -b -a whoami
```

root. Now the trap: a redirection, with the command module.

```console
$ ansible node01 -a 'echo hello > /tmp/out.txt'
```

The whole line came back as text. Now the shell module: each server writes its own name into a file.

```console
$ ansible web -m shell -a 'hostname > /tmp/hello.txt'
```

Did it work? We read the file back.

```console
$ ansible web -a 'cat /tmp/hello.txt'
```

Each server ran the line itself, so each file holds the name of its own server.

### Run it twice

Now the request itself. We will run the copy line several times, and read the colour of each answer. First, without dash b: red, FAILED. The user ops cannot write in slash etc. With dash b, on the whole group: yellow, CHANGED. The file was written on both servers. The same line again: green, SUCCESS. The file is already right, so nothing is done. That is the state, from lesson three. And with dash dash check, Ansible only says what would change. Nothing is touched. Try a risky line this way first.

```console
$ ansible web -b -m copy -a "dest=/etc/motd content='Managed by Ansible\n'"
```

The copy module, with two arguments.

- `-m copy`: the module that writes files
Dash m copy: the module that writes files.

- `dest=/etc/motd`: where the file goes
dest: where the file goes. Here, the message of the day.

- `content='Managed by Ansible\n'`: what the file contains
content: what the file must contain, in single quotes inside the double quotes.

First on node zero one, without dash b.

```console
$ ansible node01 -m copy -a "dest=/etc/motd content='Managed by Ansible\n'"
```

Destination not writable. Now with dash b, on both servers. grep keeps only the status line of each server.

```console
$ ansible web -b -m copy -a "dest=/etc/motd content='Managed by Ansible\n'" | grep '=>'
```

Changed on both. The same line, again.

```console
$ ansible web -b -m copy -a "dest=/etc/motd content='Managed by Ansible\n'" | grep '=>'
```

Success: nothing to do. Now a different content, but with dash dash check.

```console
$ ansible web -b -m copy -a "dest=/etc/motd content='Hello\n'" --check | grep '=>'
```

It would change. Did it?

```console
$ ansible web -a 'cat /etc/motd'
```

The file still says managed by Ansible. Check mode touched nothing.

### Ad hoc or playbook?

So, one line or a playbook? Ad hoc is for questions to every server, like uptime or free disk. And for one quick fix, right now. More than one step, something you will run again, something you want to keep and review: that is a playbook. And a good habit: when an ad hoc line works, it becomes the first task of a playbook. That is lesson ten.

### Recap

To recap: ansible, a pattern, dash m and a module, dash a and its arguments. No dash m means the command module, with no shell. Use shell only when you need it. Dash b becomes root. Dash dash check shows what would change. Challenge: one line that creates the folder slash srv slash acme on both servers, owned by ops. Hint: the file module. Solution in the demo repository.

Now you can change every server with one line. But how do you find the right module, and its options, with no internet? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible web -b -a whoami
ansible web -a whoami
ansible node01 -a 'echo hello > /tmp/out.txt'
ansible web -m shell -a 'hostname > /tmp/hello.txt'
ansible web -a 'cat /tmp/hello.txt'
ansible web -b -m copy -a "dest=/etc/motd content='Managed by Ansible\n'"
ansible node01 -m copy -a "dest=/etc/motd content='Managed by Ansible\n'"
ansible web -b -m copy -a "dest=/etc/motd content='Managed by Ansible\n'" | grep '=>'
ansible web -b -m copy -a "dest=/etc/motd content='Hello\n'" --check | grep '=>'
ansible web -a 'cat /etc/motd'
```

## Challenge

Challenge: one line that creates the folder slash srv slash acme on both servers, owned by ops. Hint: the file module. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
