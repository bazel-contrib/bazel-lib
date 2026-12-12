#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

# The diff_test script writes a passing JUnit XML to $XML_OUTPUT_FILE; keep it out of this test's own report.
report="$TEST_TMPDIR/gen_script.xml"
XML_OUTPUT_FILE="$report" "$TEST_SRCDIR/$TEST_WORKSPACE/$1"

if ! grep -qE '<testcase name="gen_script(&#10;)?" assertions="1" status="passed"></testcase>' "$report"; then
  echo >&2 "expected a passing testcase in the JUnit XML. Got:"
  cat >&2 "$report"
  exit 1
fi
