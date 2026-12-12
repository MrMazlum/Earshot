#!/bin/sh
# Fail if a Linux binary needs a newer glibc than the oldest system we promise.
#
#   packaging/check-glibc.sh FLOOR BINARY...
#   packaging/check-glibc.sh 2.35 receiver/target/release/earshot-tray
#
# Why this exists: v1.1.0's Linux binaries were built on GitHub's ubuntu-latest
# after it moved to Ubuntu 26.04, so they asked for glibc 2.43 and refused to
# start on Ubuntu 24.04, Pop!_OS 22.04 and everything older - with nothing in
# CI noticing. A binary's glibc requirement is the newest GLIBC_x.y symbol
# version it imports, so it can be read straight off the file.

set -eu

[ $# -ge 2 ] || { echo "usage: $0 FLOOR BINARY..." >&2; exit 2; }
FLOOR="$1"; shift

bad=0
for bin in "$@"; do
  need=$(objdump -T "$bin" | grep -oE 'GLIBC_[0-9]+(\.[0-9]+)+' | sed 's/^GLIBC_//' | sort -Vu | tail -1)
  [ -n "$need" ] || { echo "error: no glibc symbols found in $bin" >&2; exit 1; }
  newest=$(printf '%s\n%s\n' "$need" "$FLOOR" | sort -V | tail -1)
  if [ "$newest" = "$FLOOR" ]; then
    echo "ok: $bin needs glibc $need (floor $FLOOR)"
  else
    echo "::error::$bin needs glibc $need, newer than the promised floor $FLOOR"
    bad=1
  fi
done
exit "$bad"
