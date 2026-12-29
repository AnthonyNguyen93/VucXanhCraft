#!/usr/bin/env bash
# One Chrome process for every stage. These steps only read its stdout.
set -eu
cd "$RUNNER_TEMP/family"
while ! grep -q "^$1 " journey.log; do
  if [[ -f result ]]; then
    tail -60 journey.log
    exit 1
  fi
  sleep 5
done
grep "^$1 " journey.log
if [[ "$1" = "FAMILY PASS" ]]; then
  until [[ -f result ]]; do sleep 1; done
  cat journey.log
  exit "$(cat result)"
fi
