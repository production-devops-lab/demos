# Ansible Loops Explained: One Task, Many Items (loop, item, results)

![Ansible Loops Explained: One Task, Many Items (loop, item, results)](img/thumbnail.jpg)

**Video:** https://youtu.be/vs2fdjrgXPI

Ansible loops, built step by step as a picture: one task, a list, and a run for each item. We create three users with loop and item (a list of dictionaries: item.name, item.groups), keep the output readable with loop_control label, then answer the second question: what happened to each item? register with a loop gives results, one entry per item, read back with item.item and a when checked per item. Finally, when NOT to loop: a module like dnf that takes a list does it in one transaction. Exam tips: quotes around "{{ list }}", dict2items for a dictionary, with_items in old playbooks. Challenge and solution in the demos repo. Next lesson: error handling, with until, block, rescue and always.

Part of an independent RHCE EX294 course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`files.yml`](files.yml)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`users.yml`](users.yml)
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

A real job: node zero one needs three new users. Alice, bob and carol. Without loops, you write the same task three times, changing only the name. Three copies to keep in sync. With a loop, you write the task once, and you give it the list. Ansible takes the first item, runs the task with it, and alice exists. Then the second item, then the third. Same task, three runs. Inside the task, the current element has a name: item. It changes at every run. And every run has its own result: here, three times changed.

### The plan

Today: one task for many items, with loop and item. Then: how to know what happened to each item. And when not to loop at all.

You will need lesson eighteen, on conditionals. And the lab, with node zero one and node zero two. It starts with one command, and the files are in the demo repository.

### loop and item

Now the real playbook. On the left, users dot yml. On the right, the same picture. Under the task, the keyword loop, followed by the list. Each item here is a small dictionary: a name and a group. The user module reads the current item. item dot name is the name. item dot groups is the group. First run: item is alice. name becomes alice, and groups becomes adm. append true adds that group, and keeps the groups the user already has. Then bob, then carol. One task, three runs. By default, the output prints the whole item at every run. With bigger dictionaries, that gets hard to read. loop control changes how the loop behaves. Its label option decides what to print: only the name.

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

### Results of a loop

A second question: after a loop, how do you know what happened to each item? Node zero one should have three config files. The first task checks each file with stat: one run per file name. register keeps the outcome. With a loop, it keeps a list, called results: one entry per item, in order. Each entry remembers its own item, and what stat found: does the file exist, true or false. The second task loops over that list. Note the quotes: a value that starts with curly braces must be quoted. Now item is a whole result. So the file name is item dot item: the item of the first loop. And when is checked for each item: report only the files that do not exist. The label keeps the output short, as before.

We run it.

```console
$ ansible-playbook files.yml
```

Two files exist, so they are skipped. One message: cache dot conf is missing. Exactly the picture.

### When not to loop

One last rule. Some modules accept a whole list by themselves. dnf, for packages, is one of them. With a loop, dnf runs three times: three separate transactions, one package each. Give it the list instead: one call, one transaction, and faster. So, check the module's documentation. If an option takes a list, give it the list. If not, use loop.

### Recap

To recap: loop and item give you one task for many items. Old playbooks say with items: it still works, but loop is the recommended form. register with a loop gives results, one per item, read back with item dot item. A loop over a variable always goes in quotes. To loop over a dictionary, use dict to items, then item dot key and item dot value. Challenge: create three directories with one loop, and print one of three, two of three, using index var. Solution in the demo repository.

One task, many items, a result for each. Next: when a task fails, try again or repair? Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook users.yml
ssh node01 id carol
ansible-playbook files.yml
```

## Challenge

Challenge: create three directories with one loop, and print one of three, two of three, using index var. Solution in the demo repository.

When you have tried: [`challenge-solution.yml`](challenge-solution.yml).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
