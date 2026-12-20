#!/bin/sh
# No private upstream owner tools in this fork.
if [ "${1:-}" = status ]; then echo 'absent no-access -'; exit 0; fi
echo "Private AngelOS author tools are unavailable in Nocturne" >&2
exit 1
