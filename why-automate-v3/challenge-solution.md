# Why Automate? Challenge: one example answer

Task: pick one job you repeat on several machines and write it down as steps.

Example: "every server must show the same welcome message".

1. Log in to the server.
2. Open /etc/motd as root.
3. Replace the content with the agreed message.
4. Save, and check the file.
5. Log out, and repeat on the next server.

Steps 2-4 are what a playbook describes once (see motd.yml in this folder's lesson files).
Steps 1 and 5 disappear: Ansible connects to every server for you.
