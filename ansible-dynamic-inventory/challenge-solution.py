#!/usr/bin/env python3
# Ansible Dynamic Inventory, challenge. An original practice task, not a real exam question.
#
# Task: extend inventory.py so that every running server is ALSO in a group named after its
# environment (for example "prod"), next to its role group (app, db).
#
#   chmod +x challenge-solution.py
#   ansible-inventory -i challenge-solution.py --graph
#   ansible prod -i challenge-solution.py -m ping
#
# A host can be in many groups: we simply add its name to a second group.
import json, sys
from pathlib import Path

servers = json.loads((Path(__file__).parent / "servers.json").read_text())
inv = {"_meta": {"hostvars": {}}}
for s in servers:
    if s["state"] != "running":
        continue
    for group in (s["role"], s["env"]):
        inv.setdefault(group, {"hosts": []})["hosts"].append(s["name"])
    inv["_meta"]["hostvars"][s["name"]] = {"env": s["env"]}

print(json.dumps(inv if "--list" in sys.argv else {}))
