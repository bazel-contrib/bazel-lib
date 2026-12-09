#!/usr/bin/env bash
set -o nounset -o pipefail

# The diff_test script writes a failing JUnit XML to $XML_OUTPUT_FILE; keep it out of this test's own report.
if output="$(XML_OUTPUT_FILE="$TEST_TMPDIR/failing_script.xml" "$TEST_SRCDIR/$TEST_WORKSPACE/$1" 2>&1)"; then
  echo >&2 "expected the diff_test script to fail"
  exit 1
fi

expected='`echo backtick` $(echo subst) $HOME "dq" '"'sq'"' \n'
if [[ "$output" != *"$expected"* ]]; then
  echo >&2 "failure_message was not printed literally. Output:"
  echo >&2 "$output"
  exit 1
fi
