#!/usr/bin/env bash
set -o nounset -o pipefail

if ! output="$("$TEST_SRCDIR/$TEST_WORKSPACE/$1" 2>&1)"; then :; else
  echo >&2 "expected the diff_test script to fail"
  exit 1
fi

expected='`echo backtick` $(echo subst) $HOME "dq" '"'sq'"' \n'
if [[ "$output" != *"$expected"* ]]; then
  echo >&2 "failure_message was not printed literally. Output:"
  echo >&2 "$output"
  exit 1
fi
