#!/usr/bin/env sh
# Run every tests/*_test.oskl in the Oskel VM.
#   OSKEL=/path/to/oskel ./run_tests.sh
# If OSKEL_STDLIB is not set, look for ../Oskel/std next to the project.
set -eu

ROOT=$(cd "$(dirname "$0")" && pwd)
OSKEL=${OSKEL:-oskel}

if [ -z "${OSKEL_STDLIB:-}" ]; then
    for candidate in "$ROOT/../Oskel/std" "$ROOT/../../Oskel/std"; do
        if [ -d "$candidate" ]; then
            OSKEL_STDLIB="$candidate"
            break
        fi
    done
fi
export OSKEL_STDLIB
export OSKEL_MODULE_ROOT="$ROOT/src"

status=0
for test_file in "$ROOT"/tests/*_test.oskl; do
    echo "== $(basename "$test_file")"
    if ! "$OSKEL" "$test_file"; then
        status=1
    fi
done
exit "$status"
