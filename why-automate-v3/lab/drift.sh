#!/bin/bash
# Lab plumbing (not shown in the video): the "by hand" state, with a typo on node02.
printf 'Welcome to acme-app.\nMaintenance: Sundays 02:00.\n' | ssh node01 "sudo tee /etc/motd" >/dev/null
printf 'Welcome to acme-app.\nMaintenance: Sundays 20:00.\n' | ssh node02 "sudo tee /etc/motd" >/dev/null
