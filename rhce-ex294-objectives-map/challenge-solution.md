# Challenge solution: a checklist for your two weakest objective groups

**The challenge:** pick the two EX294 objective groups you know least. For each one, write a checklist
and one exam-style task, then solve the task on a fresh lab and verify it.

Below is a complete example, then a blank template you can copy. The objective groups are paraphrased
from the official exam page; Red Hat updates them, so check the current list before you start.
This course is independent and not affiliated with Red Hat. The tasks are original, on our fictional
lab setup (acme-app, node01, node02, user ops), not real exam questions.

## Step 1: rate every group (be honest)

Give each group a score: **0** = never done it, **1** = done it with notes open, **2** = can do it from
memory, with `ansible-doc` only.

| Objective group (paraphrased) | Lessons | My score |
|---|---|---|
| Managed nodes: SSH keys, sudo, privilege escalation | 1, 2, 9 | |
| Configure Ansible: ansible.cfg, static inventories, groups | 3, 4, 5 | |
| Core components: modules, docs, variables, facts | 6, 7, 12, 13 | |
| Run playbooks with ansible-playbook | 8, 9, 11 | |
| Write plays: common modules, handlers, register | 8, 10, 14 | |
| Manage content: filters, Ansible Vault | 14, 15 | |
| Loops, conditionals and error handling | coming next | |
| Jinja2 templates | coming next | |
| Roles and Content Collections | coming next | |
| ansible-navigator and execution environments | coming next | |
| Automate RHCSA tasks: packages, services, storage, users | coming next | |
| Git and VS Code basics | coming next | |

Your two weakest groups are the two lowest scores among the groups already taught (lessons 1 to 15).
For a group that is still "coming next", keep it on the list and come back after its lesson.

## Step 2: example checklist (two weak groups)

### Group A: Write plays (handlers, register)

- [ ] I can write a play with `hosts`, `become`, `gather_facts: false` and two tasks, without notes.
- [ ] I can `notify` a handler, and I know it runs **once**, at the **end** of the play, only after a change.
- [ ] I know what `meta: flush_handlers` does, and when a later failure loses a restart (`--force-handlers`).
- [ ] I can `register` a result and read `rc`, `stdout` and `failed` from it.
- [ ] I can find any module's options offline: `ansible-doc -s ansible.builtin.copy`.

**My exam-style task (about 5 minutes):** on all web hosts, write `/etc/acme-app.conf` with the line
`port=8080`. When the file changes, a handler must append `restarted` to `/tmp/acme-app-restarts.log`.

**Verify:**

```console
sre@lab:~/demo$ ansible-playbook handlers.yml        # first run: changed, RUNNING HANDLER
sre@lab:~/demo$ ansible-playbook handlers.yml        # second run: changed=0, no handler
sre@lab:~/demo$ ssh node01 cat /tmp/acme-app-restarts.log
restarted
```

### Group B: Manage content (Ansible Vault)

- [ ] I can encrypt a vars file: `ansible-vault encrypt --vault-password-file ~/.vault-pass.txt FILE`.
- [ ] I can read it back without decrypting it on disk: `ansible-vault view ...`.
- [ ] I can run a playbook with `--vault-password-file` and with `--ask-vault-pass`.
- [ ] I know `create`, `edit`, `decrypt` and `rekey`, and that `create`/`edit` open an editor.
- [ ] I never print a vaulted value: I set `no_log: true` on the tasks that handle it.

**My exam-style task (about 5 minutes):** encrypt `group_vars/web/vault.yml` (it holds `db_pass`) with
the password file `~/.vault-pass.txt`, then print only the **length** of `db_pass` on every web host.

**Verify:**

```console
sre@lab:~/demo$ head -1 group_vars/web/vault.yml
$ANSIBLE_VAULT;1.1;AES256
sre@lab:~/demo$ ansible-playbook app.yml --vault-password-file ~/.vault-pass.txt
```

The file on disk stays encrypted, and the play prints a length, never the value.

## Step 3: practise like the exam

1. Reset the lab, so the nodes are fresh, and drop the saved SSH connections:
   `bash lab/up.sh reset && rm -rf ~/.ansible/cp`
2. Solve each task from your checklist **with playbooks only**: nothing typed by hand on the nodes.
3. Verify each task: run the playbook again (**changed=0**), then check the result **on each node** with
   `ssh node01 ...` and `ssh node02 ...`.
4. Reset again and run all your playbooks once more, in order: the end state must come back from the
   playbooks alone.
5. Nothing temporary: every setting your tasks make must still be there after a reboot.

## Blank template

```markdown
### Group: ______________________   (score: _ / 2, lessons: ____)

- [ ] I can ...
- [ ] I can ...
- [ ] I know ...

**My exam-style task (about _ minutes):** ...

**Verify:** second run changed=0, then on each node: ...
```
