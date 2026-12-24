#!/usr/bin/env bash
set -o nounset -o pipefail

# The diff_test script writes a failing JUnit XML to $XML_OUTPUT_FILE; keep it out of this test's own report.
if output="$(XML_OUTPUT_FILE="$TEST_TMPDIR/stale_script.xml" "$TEST_SRCDIR/$TEST_WORKSPACE/$1" 2>&1)"; then
  echo >&2 "expected the diff_test script to fail"
  exit 1
fi

if [[ "$output" != *"< generated"* || "$output" != *"> source"* ]]; then
  echo >&2 "the two files were not compared with each other. Output:"
  echo >&2 "$output"
  exit 1
fi
