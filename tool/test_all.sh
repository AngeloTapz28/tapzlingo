#!/usr/bin/env bash
# Runs every test in five groups at once. Pass --update-goldens to redraw the
# reference screens. Output is kept in build/test_logs.
cd "$(dirname "$0")/.." || exit 1
logs=build/test_logs
mkdir -p "$logs"
run() {
  local name=$1 start=$SECONDS code
  shift
  flutter test --no-pub -r failures-only "$@" > "$logs/$name.log" 2>&1
  code=$?
  echo "$name: exit $code in $((SECONDS - start))s, $(tail -1 "$logs/$name.log" | cut -c1-100)"
  return $code
}
# The first run prepares shared files. Groups doing that at once would collide.
if [ ! -d build/unit_test_assets ]; then
  flutter test --no-pub test/unit/rules_test.dart > "$logs/first.log" 2>&1 || {
    cat "$logs/first.log"
    exit 1
  }
fi
slow='lesson_builder_test|practice_test'
run player test/widget/{lesson_player,rewards,links,recovery}_test.dart & jobs_=$!
run practice test/widget/{practice,settings,app,learn}_test.dart & jobs_="$jobs_ $!"
run build test/data/{lesson_builder,practice}_test.dart & jobs_="$jobs_ $!"
run rest test/unit test/perf $(ls test/data/*_test.dart | grep -vE "$slow") & jobs_="$jobs_ $!"
run screens "$@" test/screens & jobs_="$jobs_ $!"
failed=0
for job in $jobs_; do wait "$job" || failed=1; done
exit $failed
