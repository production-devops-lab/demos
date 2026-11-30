#!/usr/bin/env bash
# Challenge (Production Case Files, case 1, lesson 2): as user 1000 with only CAP_DAC_READ_SEARCH, try to
# delete app.log through a WRITABLE mount. What happens, and why?
# capture.py: run (this file also runs during the recording session, to check the answer)
#
# Answer: Permission denied. Deleting a file is a WRITE to its folder (the folder's list of names changes),
# and DAC_READ_SEARCH only skips the checks for reading files and for listing/entering folders. The file
# stays. (With DAC_OVERRIDE the delete would succeed: one more reason not to give it to a log reader.)
set -uo pipefail
podman run --rm --user 1000:1000 --cap-drop ALL --cap-add DAC_READ_SEARCH \
  -v ./logs:/var/log/acme-app docker.io/library/alpine:3.20 rm /var/log/acme-app/app.log
echo "exit code: $? (not 0 = the delete was refused)"
ls logs/app.log
