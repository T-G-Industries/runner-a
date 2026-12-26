#!/usr/bin/env bash
# Get one commit's files. The key is removed before anything fetched is run.
set -euo pipefail
ref=$(jq -r '.inputs.ref' "$GITHUB_EVENT_PATH")
[[ $ref =~ ^[0-9a-f]{40}$ ]] || { echo "bad input"; exit 2; }

w="$RUNNER_TEMP/w"
mkdir -p "$w/src" "$w/home"
trap 'rm -f "$w/k"' EXIT
( umask 077; printf '%s\n' "$K" > "$w/k" )
echo 'github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl' > "$w/h"
export GIT_SSH_COMMAND="ssh -i $w/k -o IdentitiesOnly=yes -o UserKnownHostsFile=$w/h -o StrictHostKeyChecking=yes"

git init -q --bare "$w/g"
git -C "$w/g" fetch -q "git@github.com:${R}.git" '+refs/heads/*:refs/heads/*' >/dev/null 2>&1 || { echo "fetch failed"; exit 1; }
# only commits that sit on one of our own branches
git -C "$w/g" cat-file -e "${ref}^{commit}" 2>/dev/null || { echo "unknown ref"; exit 1; }
[ -n "$(git -C "$w/g" for-each-ref --contains "$ref" refs/heads)" ] || { echo "unknown ref"; exit 1; }
git -C "$w/g" archive "$ref" 2>/dev/null | tar -x -C "$w/src" 2>/dev/null || { echo "unpack failed"; exit 1; }
rm -rf "$w/g"
echo "fetch ok"
