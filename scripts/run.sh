#!/usr/bin/env bash
# Run the fetched tests. Only fixed words and part numbers reach the public log.
set -uo pipefail
group=$(jq -r '.inputs.group' "$GITHUB_EVENT_PATH")
[[ $group =~ ^[a-z0-9]{1,12}$ ]] || { echo "bad input"; exit 2; }
w="$RUNNER_TEMP/w"
: > "$w/result"
cd "$w/src" || exit 1
env -i PATH="$PATH" HOME="$w/home" LANG=C.UTF-8 \
  timeout 25m bash ci/run.sh "$group" "$w/result" > "$w/log" 2>&1
code=$?
grep -E '^part [0-9]{1,3}: (passed|failed|partly|skipped)$' "$w/result" | head -300
for s in passed failed partly skipped; do echo "$s: $(grep -c ": $s\$" "$w/result")"; done
if [ "$code" -eq 0 ]; then echo "done"; else echo "not clean"; exit 1; fi
