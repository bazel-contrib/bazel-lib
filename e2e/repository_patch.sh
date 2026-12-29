#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

# An edit of a patch file must fetch the repository that it patches again.

cd "$(dirname "$0")/repository_patch"
cp greeting.patch greeting.patch.orig
trap 'mv greeting.patch.orig greeting.patch' EXIT

function assert_greeting {
  bazel build //:greeting
  local actual
  actual="$(cat bazel-bin/greeting.txt)"
  if [ "$actual" != "$1" ]; then
    echo "ERROR: expected the patched file to have '$1', got '$actual'"
    exit 1
  fi
}

assert_greeting first
sed 's/first/second/' greeting.patch.orig > greeting.patch
assert_greeting second
echo "All tests passed"
