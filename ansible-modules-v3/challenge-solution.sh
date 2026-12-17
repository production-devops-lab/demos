#!/usr/bin/env bash
# Lesson 9 challenge: find the module that sets the hostname, and its required option, with ansible-doc only.
ansible-doc -l ansible.builtin | grep -i hostname      # -> ansible.builtin.hostname   Manage hostname
ansible-doc hostname | grep -A1 'Name of the host'      # -> name (in red: required), type: str
# The task, ready to copy into a playbook:
#   - name: Set the hostname
#     ansible.builtin.hostname:
#       name: web01.example.com
