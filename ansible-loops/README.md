# Ansible Loops: loop, loop_control and until

![Ansible Loops: loop, loop_control and until](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

Ansible loops, shown on a live lab: a task that fails twice and still succeeds, because it waits with until, retries and delay for acme-app to be ready. Then loop over a list of dictionaries to create three users (item.name, item.groups), loop_control with label for a short readable output, and register with a loop: one entry per item in results, read back with item.item and a when that is checked per item. Exam tips: a module that takes a list beats a loop, quotes around "{{ list }}", and dict2items for a dictionary. Challenge and solution in the demos repo.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`files.yml`](files.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`users.yml`](users.yml)
- [`wait.yml`](wait.yml)
- [`challenge-solution.yml`](challenge-solution.yml) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
rm -rf ~/.ansible/cp
ssh node01 "sudo rm -f /tmp/acme-ready; for u in alice bob carol; do sudo userdel -r \$u 2>/dev/null; done; sudo mkdir -p /etc/acme-app; sudo touch /etc/acme-app/app.conf /etc/acme-app/db.conf; sudo rm -f /etc/acme-app/cache.conf" >/dev/null 2>&1; true
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

Ansible loops: loop, loop control and until. Watch this play: it starts acme app, then waits for it.

```console
$ ansible-playbook wait.yml
```

The wait task failed twice, and still ended ok: it tried again until acme app was ready. That is until. Then we loop over lists, and read the results of a loop.

### until

```
- name: Start acme-app and wait for it
  hosts: app
  gather_facts: false
  tasks:
    - name: Start acme-app (ready after about 7 seconds)
      ansible.builtin.shell: (sleep 7; touch /tmp/acme-ready) >/dev/null 2>&1 &
```

A play on the app group, without facts. The first task plays the part of acme app: in the background, it creates a ready file after seven seconds.

```
    - name: Wait until acme-app is ready
      ansible.builtin.command: test -f /tmp/acme-ready
      register: ready
      until: ready.rc == 0
      retries: 5
      delay: 3
      changed_when: false
```

test dash f checks the file. register keeps the result. until: the task is done only when this condition is true. Up to five more tries, three seconds apart. Without them, the defaults are three tries, five seconds apart. And changed when false: waiting changes nothing.

Each failed try prints failed, retrying. That is not an error yet. Only when the last retry is still false does the task fail. The registered result has attempts: how many tries it took. And to wait for a port or a file, the wait for module is built for exactly that.

### loop

```
- name: acme-app users
  hosts: app
  tasks:
    - name: Create the users
      ansible.builtin.user:
        name: "{{ item.name }}"
        groups: "{{ item.groups }}"
        append: true
      loop:
        - { name: alice, groups: adm }
        - { name: bob, groups: users }
        - { name: carol, groups: adm }
```

A play on node zero one, and one task: create the users. loop takes a list. Here, three items, and each item is a small dictionary: a name and a group. The task runs once per item. item is the current one: item dot name, item dot groups.

```
      loop_control:
        label: "{{ item.name }}"
```

loop control changes how the loop behaves. label decides what the output prints for each item: only the name, not the whole dictionary.

We run it.

```console
$ ansible-playbook users.yml
```

One task, three changed lines, each with just the name. We run it again.

```console
$ ansible-playbook users.yml
```

Second run: ok for every user. The user module checks first, so the loop is safe to repeat.

```console
$ ssh node01 id carol
```

So far: until, retries and delay try again until the condition is true. loop runs one task for many items, and item is the current one. Next: what does register keep from a loop? If this helps, subscribe: the whole RHCE course is coming.

### Results of a loop

```
- name: acme-app config files
  hosts: app
  gather_facts: false
  tasks:
    - name: Is each config file there?
      ansible.builtin.stat:
        path: "/etc/acme-app/{{ item }}"
      loop: [app.conf, db.conf, cache.conf]
      register: conf_files
```

Another play on node zero one, without facts. stat checks a path. The loop checks three config files, one per item. With a loop, register keeps a list, called results: one entry per item.

```
    - name: Report the missing ones
      ansible.builtin.debug:
        msg: "missing: {{ item.item }}"
      loop: "{{ conf_files.results }}"
      loop_control:
        label: "{{ item.item }}"
      when: not item.stat.exists
```

The second task only prints a message. Now we loop over the results. Note the quotes: a value that starts with curly braces needs them. Each result remembers its own item, as item dot item: the file name. And when is checked per item: report only the files that do not exist.

We run it.

```console
$ ansible-playbook files.yml
```

Two files exist, so they are skipped. One message: cache dot conf is missing.

Exam tips. If a module takes a list, like dnf with several names, skip the loop: it is one transaction. A loop over a variable always goes in quotes. To loop over a dictionary, use dict to items, then item dot key and item dot value. Old playbooks say with items. It still works, but loop is the recommended form.

### Recap

To recap: until, retries and delay, with attempts in the result. loop, item, and loop control with label. register with a loop gives results, read back with item dot item. Challenge: create three directories with one loop, and print one of three, two of three, using index var. Solution in the demo repository.

Loops, results and until: one task, many items, at the right moment. Next in this course: error handling, with block, rescue and always. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook wait.yml
ansible-playbook users.yml
ssh node01 id carol
ansible-playbook files.yml
```

## Challenge

Challenge: create three directories with one loop, and print one of three, two of three, using index var. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
