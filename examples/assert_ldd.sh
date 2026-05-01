#!/usr/bin/env bash
# Usage: assert_ldd.sh <target> <pattern>...
# A pattern prefixed with "!" asserts the output does NOT contain the rest of the pattern.
set -euo pipefail

target="$1"
shift

actual=$(ldd "$target" 2>&1 || true)
echo "ldd output:"
echo "$actual"

status=0
for pattern in "$@"; do
  if [[ "$pattern" == !* ]]; then
    needle="${pattern#!}"
    if [[ "$actual" == *"$needle"* ]]; then
      echo "FAIL: expected ldd output to NOT contain: $needle"
      status=1
    fi
  else
    if [[ "$actual" != *"$pattern"* ]]; then
      echo "FAIL: expected ldd output to contain: $pattern"
      status=1
    fi
  fi
done

if [[ "$status" -eq 0 ]]; then
  echo "PASS"
fi
exit "$status"
