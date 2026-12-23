#!/usr/bin/env bash
# Lesson 14 challenge: add log_level=info to the config, preview it on node02 only, then apply it.
# 1. In config.yml, under "workers=8", add the line (same indent):   log_level=info
# 2. Preview on node02 only: one "+log_level=info" line in the diff, nothing written.
ansible-playbook config.yml --check --diff --limit node02
# 3. Apply it everywhere, keeping the diff as a record (the handler restarts acme-app once per server).
ansible-playbook config.yml --diff
