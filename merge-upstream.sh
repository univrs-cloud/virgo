#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

git fetch upstream arm64
merge_status=0
git merge --no-ff --no-commit upstream/arm64 || merge_status=$?
if ! git rev-parse -q --verify MERGE_HEAD > /dev/null; then
	exit "$merge_status"
fi

git rm -rq --ignore-unmatch stage3 stage4 stage5 export-noobs stage2/04-cloud-init
if [ -n "$(git diff --name-only --diff-filter=U)" ]; then
	echo "Resolve the remaining conflicts, then run git commit." >&2
	exit 1
fi
git commit --no-edit
