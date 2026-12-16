# The RHCE Exam (EX294) Explained Simply: What It Asks and How It's Graded (2026)

![The RHCE Exam (EX294) Explained Simply: What It Asks and How It's Graded (2026)](img/thumbnail.jpg)

**Video:** https://youtu.be/r3nRyHGD1nw

The RHCE exam, EX294, explained simply, as it is in 2026. Where it sits (RHCSA first, then EX294), its new official name (Red Hat Certified Advanced System Administrator in Ansible: pass it as an RHCSA and you become a Red Hat Certified Engineer in Ansible), and the part that matters most: how it is graded. Your playbooks are applied to freshly installed systems, then the systems are rebooted and the end state is checked. So a fix typed by hand does not count, playbooks must work on clean systems, and everything must survive a reboot. Then the objectives in four groups (setting up, writing playbooks, organizing your work, automating RHCSA jobs) and how to practice on a small lab. Lesson 1 of "Ansible from Zero to RHCE (EX294)". Exam objectives change with product versions: always check the official Red Hat page before you book. No real exam questions are used in this course.

Independent course. It is not affiliated with, sponsored by or endorsed by Red Hat.

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

The RHCE exam, E X two nine four, explained simply: what it asks, and how it is graded. By the end, you will know exactly what you are preparing for. Start from RHCSA: the exam where you administer one Linux server, by hand. Users, packages, services, storage. E X two nine four asks for the same jobs, but automated with Ansible, on several servers at once. Since 2026, Red Hat calls it the Red Hat Certified Advanced System Administrator in Ansible exam. Most people still call it the RHCE exam. Pass it while you hold RHCSA, and you become a Red Hat Certified Engineer in Ansible. So RHCSA comes first. Ansible does not replace knowing Linux: it automates what you already know how to do.

### How it is graded

Now the part that matters most: how it is graded. You get several systems, and a list of tasks. Each task describes an end state, not the steps. For example: a user exists, a service runs and is enabled, a file has this content. You write playbooks that bring the systems to those states. Then the graders take freshly installed systems, and apply your playbooks to them. They reboot the systems, and they check the end state. Three consequences. First: a fix you typed by hand does not count. Only your playbooks do. Second: your playbooks must work on a clean system, from start to end, and be safe to run again. Third: everything must survive a reboot. A service that runs, but is not enabled, is a failed task. And there is no internet, and no notes. The documentation shipped with the product is usually there: that is why ansible doc matters.

### What it covers

What does it cover? The official objectives fit in four groups. Setting up: the control node and its configuration, the inventory, and managed nodes you reach with SSH keys and sudo. Writing playbooks: modules, variables and facts, conditionals, loops, handlers and error handling. Organizing and protecting your work: templates, Vault for secrets, roles and collections, and Git and VS Code for your files. And automating the RHCSA jobs: packages, services, the firewall, storage, users and scheduled tasks. This path covers every group, in this order. Objectives change with product versions, so check the official page before you book.

### How to practice

How will you practice? On a small lab: one control node, and two managed nodes. We build it together in lesson seven, on any Linux machine. Three habits, from day one. Type every command yourself: watching is not practice. Look things up with ansible doc, as you will in the exam. And often rebuild the lab, and run your playbooks on the clean systems: exactly what the graders do.

### Recap

To recap: RHCSA first, then E X two nine four automates those same jobs with Ansible. It is graded on fresh systems, with your playbooks, after a reboot. Four groups of objectives, and this path covers them all.

Now you know the target. Next question: why automate at all, instead of doing it by hand? Subscribe, and it finds you.

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
