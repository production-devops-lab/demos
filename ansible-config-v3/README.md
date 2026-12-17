# Which ansible.cfg Is Ansible Using? The Control Node Config, Explained Simply

![Which ansible.cfg Is Ansible Using? The Control Node Config, Explained Simply](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Which settings is Ansible really using? The same command works in one folder and finds no hosts in another, because Ansible reads ONE configuration file, found in four places in order: the ANSIBLE_CONFIG variable, ./ansible.cfg, ~/.ansible.cfg, /etc/ansible/ansible.cfg. The first one wins, and files are never merged. Then we read our ansible.cfg line by line, with a picture of what each line does (inventory, remote_user, forks, interpreter_python, become), prove it with ansible --version, ansible-config dump --only-changed and a whoami that answers root, and finish with two traps. Lesson 5 of "Ansible from Zero to RHCE (EX294)".

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`elsewhere/notes.txt`](elsewhere/notes.txt)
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
ansible-config() { command ansible-config "$@" | cat; }
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Which settings is Ansible really using? Here is a puzzle: the same command works in one folder, and finds no hosts in another. The reason: Ansible reads one configuration file, and only one. It looks for it in four places, in this order. First: the ANSIBLE CONFIG environment variable, if it is set. Second: ansible.cfg in the current folder. Third: a hidden file, dot ansible.cfg, in your home folder. Fourth: the system file, in slash etc slash ansible. The first one found wins. The others are ignored completely: settings are never merged from two files. In the project folder, Ansible found our file, with our inventory. In the other folder, it found nothing: no inventory, so no hosts.

### The plan

Now we ask Ansible which file it uses. We read our ansible dot cfg, line by line. And we prove the settings, then look at two traps.

You will need lesson three, where we ran our first ping. And lesson four, on reading structured files.

### Which file?

ansible dash dash version tells us. The second line is the one we want.

```console
$ ansible --version
```

The config file is the ansible.cfg in our project folder. Now we move to the other folder.

```console
$ cd elsewhere
```

And we ask again.

```console
$ ansible --version
```

None: no variable, no file here, none in home, none in slash etc. So the ping finds no inventory.

```console
$ ansible all -m ping
```

Only the implicit localhost, which does not match all. Back to the project folder.

```console
$ cd ..
```

### Line by line

Now our ansible.cfg. On the left, the file. On the right, what each line does. It is an INI file: sections in square brackets, and one setting per line. The defaults section holds the general settings. inventory: the list of servers to use, so you do not type it every time. A relative path is relative to the config file. remote user: the user Ansible logs in as, on every server. Here, ops. forks: how many servers Ansible works on at the same time. The default is five; here, ten. interpreter python: which Python runs the modules on the servers, so Ansible does not have to guess. The privilege escalation section. become, true: every task runs as another user. Through sudo, as root. So Ansible logs in as ops, and the work is done as root.

### Prove it

```console
$ ansible-config dump --only-changed -t base
```

One command shows every setting that differs from the defaults, and where it came from.

- `ansible-config`: the tool for Ansible's settings
ansible config: the tool for Ansible's settings.

- `dump`: print the settings
dump: print the settings.

- `--only-changed`: only those not at their default
Dash dash only changed: only the ones that are not at their default value.

- `-t base`: only Ansible's own settings, not every plugin
Dash t base: only Ansible's own settings, not those of every plugin.

```console
$ ansible all -a whoami
```

And to prove become, we ask the servers who is running the command.

- `ansible all`: a one-off task, on every server
ansible all: a one-off task, on every server in the inventory.

- `-a whoami`: the command to run: whoami
Dash a whoami: the command to run. It prints the user that runs it.

First, what is really set.

```console
$ ansible-config dump --only-changed -t base
```

Each line: the setting, the file it came from, and the value. The inventory became a full path, next to the config file. Now, who does the work?

```console
$ ansible all -a whoami
```

We logged in as ops, but the answer is root, on both servers. That is become.

### Two traps

Two traps. First: files are never merged. If you have a dot ansible.cfg in your home, the system file is not read at all. Second: if the project folder is writable by everyone, Ansible ignores its ansible.cfg, for security, with only a warning. Shared folders from virtual machines are often like that. And one useful exception: every setting also has an environment variable. ANSIBLE FORKS equals twenty changes only that setting, only for that command.

### Recap

To recap: one config file, the first found among the variable, the current folder, home, and slash etc. Check it with ansible dash dash version, and ansible config dump, only changed. remote user logs in, and become does the work as root. Challenge: from the elsewhere folder, ping both nodes without copying any file. Solution in the demo repository.

Now you know which settings Ansible uses. Next question: how do you tell it exactly which servers to touch? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible --version
cd elsewhere
ansible all -m ping
cd ..
ansible-config dump --only-changed -t base
ansible all -a whoami
```

## Challenge

Challenge: from the elsewhere folder, ping both nodes without copying any file. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
