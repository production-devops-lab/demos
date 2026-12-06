# RHCE EX294 Objectives Map: Every Exam Topic and Where to Learn It

![RHCE EX294 Objectives Map: Every Exam Topic and Where to Learn It](img/thumbnail.jpg)

**Video:** https://youtu.be/Ltdi5Q5AvfM

Every RHCE EX294 objective on one map, each linked to the lesson of this course that teaches it, plus what is coming next. What the exam is today: the official name is now Red Hat Certified Advanced System Administrator in Ansible exam, still called the RHCE exam, based on RHEL 9 and hands-on: your playbooks are run on freshly installed systems, with no Internet and only the product documentation, and every change must survive a reboot. Then a study order, and the exam tip proven in our lab: reset the nodes, run your playbook on fresh systems, run it again for changed=0, and verify on the node. Challenge checklist in the demos repo.

This is an independent course. It is not affiliated with, sponsored by or endorsed by Red Hat. Exam objectives are paraphrased; always check the official exam page, because Red Hat updates them.

## Files in this folder

- [`ansible.cfg`](ansible.cfg)
- [`inventory.ini`](inventory.ini)
- [`lab/up.sh`](lab/up.sh)
- [`site.yml`](site.yml)
- [`challenge-solution.md`](challenge-solution.md) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
if [ -f .lab-reset ]; then bash lab/up.sh; else bash lab/up.sh reset && touch .lab-reset; fi >/dev/null 2>&1
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

RHCE EX294 objectives map: every exam topic, and the lesson that teaches it. First, our lab runs a playbook on two fresh nodes.

```console
$ ansible-playbook site.yml
```

Both nodes changed, nothing failed. By the end, you have the full map, a study order, and a checklist.

**EX294 objectives map**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 460, "nodeSpacing": 26, "rankSpacing": 26}}}%%
flowchart LR
  a["<b>Managed nodes</b><br/>L1 · L2 · L9"] ~~~ b["<b>Configure Ansible</b><br/>L3 · L4 · L5"] ~~~ g["<b>Loops, conditionals,<br/>error handling</b><br/>next"] ~~~ h["<b>Jinja2 templates</b><br/>next"]
  c["<b>Core components</b><br/>L6 · L7 · L12 · L13"] ~~~ d["<b>Run playbooks</b><br/>L8 · L9 · L11"] ~~~ i["<b>Roles and<br/>Content Collections</b><br/>next"] ~~~ j["<b>ansible-navigator,<br/>execution environments</b><br/>next"]
  e["<b>Write plays</b><br/>L8 · L10 · L14"] ~~~ f["<b>Manage content</b><br/>L14 · L15"] ~~~ k["<b>Automate<br/>RHCSA tasks</b><br/>next"] ~~~ l["<b>Git and VS Code<br/>basics</b><br/>next"]
  x["<b>green</b> = taught in lessons 1 to 15"] ~~~ y["<b>amber</b> = coming next"]
  classDef done fill:#1f6f43,stroke:#3fb950,color:#ffffff
  classDef next fill:#3a2a0d,stroke:#d29922,color:#ffffff
  classDef key1 fill:none,stroke:none,color:#3fb950
  classDef key2 fill:none,stroke:none,color:#d29922
  class a,b,c,d,e,f done
  class g,h,i,j,k,l next
  class x key1
  class y key2
```

Here is the finished map. Green groups are already taught in lessons one to fifteen, with the lesson numbers. Amber groups come next in this course.

First, what E X two nine four is today, and how it runs. Then every objective group, linked to the lesson that teaches it. Then a study order, and one exam tip, proven in the lab.

You will need the practice lab from lesson one. Linux basics, from the course Linux from Zero. New to Ansible? Start with Ansible from Zero.

### The exam

- `exam objective — A skill the exam can ask you to show (like one line of a course syllabus)`: 
An exam objective is a skill the exam can ask you to show. Like one line of a syllabus.

The official name is now: Red Hat Certified Advanced System Administrator in Ansible exam. Most people still call it the RHCE exam. If you already hold the RHCSA, passing it earns you the Red Hat Certified Engineer in Ansible. And it is based on Red Hat Enterprise Linux nine.

It is hands-on: you write and run playbooks. Your playbooks are run on freshly installed systems. A fix typed by hand never reaches them. There is no Internet. Only the product documentation is there. And every change must survive a reboot.

### The objectives

Managed nodes: lessons one, two and nine. Configuring Ansible: lessons three to five. Core components, like modules, variables and facts: lessons six, seven, twelve and thirteen. Running playbooks: lessons eight, nine and eleven. Writing plays, with handlers and register: lessons eight, ten and fourteen. Managing content, with filters and Vault: fourteen and fifteen.

Six groups come next. Plus the RHCSA skills themselves, which get their own course. Loops, conditionals and error handling. Jinja two templates. Roles and content collections. Ansible navigator, and execution environments. Automating RHCSA tasks: packages, services, storage and users. And the basics of Git and VS Code.

So far: the exam is hands-on, on fresh systems, with no Internet, and reboot-proof. Six groups are covered by lessons one to fifteen, and six come next. Next: a study order, then the exam tip, proven. If this is helping, subscribe: the next lesson is a mock exam, solved.

### Study plan

Study in this order. One: the lab and the config, lessons one to five. Two: ad hoc commands and the docs, lessons six and seven. Three: playbooks, lessons eight to eleven. Four: data. Variables, facts, register and Vault, lessons twelve to fifteen. Five: flow control, templates and roles, coming next. Six: timed mock exams, always on a fresh lab.

### Exam tip

```
- name: Prepare acme-app
  hosts: web
  become: true
  gather_facts: false
  tasks:
    - name: Write the app config
      ansible.builtin.copy:
        dest: /etc/acme-app.conf
        content: "version=1.0\n"
```

Now the exam tip, proven. This is the playbook from the start: the web group, with sudo, and no facts. One task: copy writes slash etc slash acme app dot conf, with one line.

```console
$ bash lab/up.sh reset && rm -rf ~/.ansible/cp
```

To test like a grader, we need fresh nodes. Our lab script can make them.

- `bash`: run a script
bash runs a script.

- `lab/up.sh`: the lab script from Lesson 1
lab slash up dot sh is the lab script from lesson one.

- `reset`: fresh /etc /home /tmp /opt /srv
reset gives each node a fresh slash etc, home, tmp, opt and srv. Our stand-in for a fresh install.

- `&&`: then, only if it worked
Double ampersand: then, only if the reset worked.

- `rm -rf ~/.ansible/cp`: drop saved SSH connections
A lab detail. Ansible keeps SSH connections open for a while, to the old nodes. We remove them.

First, run the playbook a second time. A good playbook changes nothing now.

```console
$ ansible-playbook site.yml
```

Now we reset the nodes, as if they were freshly installed.

```console
$ bash lab/up.sh reset && rm -rf ~/.ansible/cp
```

Is our file still on node zero one? No. A fresh node has no acme app config.

```console
$ ssh node01 cat /etc/acme-app.conf
```

The playbook alone must rebuild the end state. We run it on the fresh nodes.

```console
$ ansible-playbook site.yml
```

And we verify on the node itself, like a grader would.

```console
$ ssh node01 cat /etc/acme-app.conf
```

The tip: your playbooks are graded on fresh systems. If you fixed something by hand, put the fix in a playbook too. Before you finish: a fresh run, then a second run with changed zero. And nothing temporary: every setting must still be there after a reboot.

### Recap

To recap: E X two nine four is hands-on, on RHEL nine, and your playbooks run on fresh systems. Six groups are covered, and six come next. Study in order, and finish with timed mock exams. Your challenge: pick the two groups you know least. Write a checklist and one exam-style task for each, then solve it on a fresh lab. A sample is in the demo repository.

You have the map and the order. Next lesson: Mock Exam 1, four original tasks, solved step by step. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
ansible-playbook site.yml
bash lab/up.sh reset && rm -rf ~/.ansible/cp
ssh node01 cat /etc/acme-app.conf
```

## Challenge

Your challenge: pick the two groups you know least. Write a checklist and one exam-style task for each, then solve it on a fresh lab. A sample is in the demo repository.

When you have tried: [`challenge-solution.md`](challenge-solution.md).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
