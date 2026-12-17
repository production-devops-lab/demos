#!/bin/bash
# Preparing Managed Nodes, challenge: verify node02 with the same five checks.
# An original practice task, not a real exam question.
ssh node02 whoami                          # 1+2+3: SSH works, user ops, key login (no password asked)
ssh node02 'ls -l .ssh/authorized_keys'    # 3: the public key, readable only by ops
ssh node02 sudo -n whoami                  # 4: root, without a password (-n: never ask)
ssh node02 python3 --version               # 5: Python is there
ansible node02 -m ping                     # all of them at once: pong
