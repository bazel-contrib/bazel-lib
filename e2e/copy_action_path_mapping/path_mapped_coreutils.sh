#!/bin/sh
# Stands in for coreutils in `CopyFile` actions (`coreutils cp SRC DST`).
# Fails if the action was not path mapped.
#
# The real `coreutils` binary is embedded after the `__COREUTILS__` marker line in order to meet
# the single-file requirements of the `@bazel_lib//lib:coreutils_toolchain_type` toolchain.
#
# At runtime the binary is extracted from `$0` (everything after the marker line) and run. The
# `exit` before the marker stops the shell from reading the binary as script.
set -eu

if [ "$#" -ne 3 ] || [ "$1" != cp ]; then
    echo "expected 'cp SRC DST', got: $*" >&2
    exit 1
fi

case "$3" in
bazel-out/cfg/*) ;;
*)
    echo "CopyFile action was not path mapped: $*" >&2
    exit 1
    ;;
esac

case "$2" in
bazel-out/cfg/*) ;;
bazel-out/*)
    echo "CopyFile source was not path mapped: $*" >&2
    exit 1
    ;;
esac

# Extract the embedded binary. The first exact `__COREUTILS__` line is the marker below, as it
# precedes the binary.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
marker=$(grep -an '^__COREUTILS__$' "$0" | head -n 1 | cut -d: -f1)
tail -n +"$((marker + 1))" "$0" >"$tmp/coreutils"
chmod +x "$tmp/coreutils"
"$tmp/coreutils" "$@"
exit
# The coreutils binary is appended after the next line, which must stay last in this file.
__COREUTILS__
