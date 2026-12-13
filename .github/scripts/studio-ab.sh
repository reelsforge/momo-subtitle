#!/usr/bin/env bash
# Runs the studio smoothness test on two builds alternately, in one emulator
# session, so drift over the run lands on both instead of on whichever ran
# later. Called from the workflow as a single line, because the runner executes
# each line of a script: block separately and a loop written inline breaks.
set -u
ROUNDS="${1:-2}"
mkdir -p ab-out
for round in $(seq 1 "$ROUNDS"); do
  for side in a b; do
    adb uninstall com.momosubtitle.app > /dev/null 2>&1
    adb install -r "apk-$side.apk"
    adb install -r "test-$side.apk"
    adb shell am instrument -w -r \
      -e class com.momosubtitle.app.StudioSmoothnessTest \
      com.momosubtitle.app.test/androidx.test.runner.AndroidJUnitRunner \
      > "ab-out/round$round-$side.log" 2>&1
    grep -E "drag:|add:|style sheet:" "ab-out/round$round-$side.log" | sed "s/^/round$round-$side /"
  done
done
echo "--- summary ---"
grep -hE "drag:|add:|style sheet:" ab-out/*.log
