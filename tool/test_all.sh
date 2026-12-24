#!/usr/bin/env bash
# Runs every test, then the speed check by itself. Pass --update-goldens to
# redraw the reference screens. Output is kept in build/test_logs.
#
# Do not run several "flutter test" at once: each one replaces the shared
# sqlite3.dll when it starts, and Windows refuses while another has it loaded.
# A single run already spreads the test files over the processor's cores.
cd "$(dirname "$0")/.." || exit 1
logs=build/test_logs
mkdir -p "$logs"
failed=0
run() {
  local name=$1 start=$SECONDS code
  shift
  flutter test --no-pub -r failures-only "$@" > "$logs/$name.log" 2>&1
  code=$?
  echo "$name: exit $code in $((SECONDS - start))s, $(tail -1 "$logs/$name.log" | cut -c1-100)"
  if [ $code -ne 0 ]; then
    failed=1
    grep -F '[E]' "$logs/$name.log"
  fi
}
run tests --exclude-tags perf "$@"
# Alone, so that other tests cannot slow it down.
run speed --tags perf
exit $failed
