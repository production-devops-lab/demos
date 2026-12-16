#!/usr/bin/env python3
# Dynamic inventory: built from servers.json, at every run.
import json, sys
from pathlib import Path

servers = json.loads((Path(__file__).parent / "servers.json").read_text())
inv = {"_meta": {"hostvars": {}}}
for s in servers:
    if s["state"] != "running":
        continue
    inv.setdefault(s["role"], {"hosts": []})["hosts"].append(s["name"])
    inv["_meta"]["hostvars"][s["name"]] = {"env": s["env"]}

print(json.dumps(inv if "--list" in sys.argv else {}))
