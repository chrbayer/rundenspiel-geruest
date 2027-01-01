#!/usr/bin/env bash
# Runs everything that has to be fine before a commit. Exit code 1 if anything
# failed.
set -u
cd "$(dirname "$0")"
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT
flutter pub get >"$logs/get" 2>&1 || { cat "$logs/get"; exit 1; }

run() { # name, folder, command...
  local name=$1 folder=$2
  shift 2
  (cd "$folder" && timeout 180 "$@") >"$logs/$name" 2>&1
  echo $? >"$logs/$name.code"
}
run format . dart format --output=none --set-exit-if-changed packages &
run analyze . flutter analyze --no-pub &
run frame packages/turn_frame dart test -r failures-only &
run server packages/turn_frame_server dart test -r failures-only &
run app packages/turn_frame_app flutter test --no-pub --timeout 40s -r failures-only &
run scanner packages/turn_frame_scanner flutter test --no-pub --timeout 40s -r failures-only &
wait

failed=0
for name in format analyze frame server app scanner; do
  if [ "$(cat "$logs/$name.code")" = 0 ]; then
    echo "ok      $name"
  else
    echo "FAILED  $name"
    tail -60 "$logs/$name"
    failed=1
  fi
done
exit $failed
