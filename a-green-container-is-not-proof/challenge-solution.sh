#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 6): write a check that FAILS (exit code 1) when no line
# of fluent-bit.conf sets Path to *.log.
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Answer: let grep do it. `grep -q` prints nothing and only sets the exit code: 0 found, 1 not found.
# The pattern allows spaces before Path (the lesson's trap) and needs the line to end with /*.log
# (backslashes make * and . plain characters).
#   grep -q '^ *Path .*/\*\.log$' fluent-bit.conf || { echo "edit FAILED: no Path ends with *.log"; exit 1; }
# Put it right after the sed, in the same script: a silent no-match now stops everything.
set -u
check() { grep -q '^ *Path .*/\*\.log$' "$1" || { echo "$1: edit FAILED, no Path ends with *.log"; return 1; }; echo "$1: OK"; }

# on the lesson's fixed file: passes
check fluent-bit.conf; echo "exit code: $?"

# on a copy of the original line: fails, as it should
printf '[INPUT]\n    Name  tail\n    Path  /var/log/acme-app/app.log\n' > before.conf
check before.conf; echo "exit code: $?"
rm -f before.conf
