#!/bin/bash
# How Ansible Works, challenge: keep the module file for the command module, and find it.
# An original practice task, not a real exam question.
ANSIBLE_KEEP_REMOTE_FILES=1 ansible node01 -m command -a uptime
ssh node01 find .ansible/tmp -name 'AnsiballZ_*'
# Expected: .ansible/tmp/ansible-tmp-<id>/AnsiballZ_command.py
# Clean up when you are done:
ssh node01 'rm -rf .ansible/tmp/ansible-tmp-*'
