#!/usr/bin/env bash
# Lesson 8 challenge: the folder /srv/acme on both web servers, owned by ops, in one ad hoc command.
# The file module with state=directory creates it (and changes nothing when it is already right).
ansible web -b -m file -a 'path=/srv/acme state=directory owner=ops group=ops mode=0755'
