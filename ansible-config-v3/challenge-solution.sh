#!/bin/bash
# Which ansible.cfg, challenge: from elsewhere/, ping both nodes without copying any file.
# An original practice task, not a real exam question.
cd elsewhere
# Option 1: point ANSIBLE_CONFIG at the project's file, for this command only.
ANSIBLE_CONFIG=../ansible.cfg ansible all -m ping
# Option 2: no config at all, but give the inventory and the user on the command line
# (become is not needed for ping).
ansible all -i ../inventory.ini -u ops -m ping
