#!/usr/bin/env bash
# Checks the Python formulae among the comma-separated FORMULAE against their version in the first parent.
set -euo pipefail

scripts="$(cd "$(dirname "$0")" && pwd)"
base="$(mktemp)"
trap 'rm -f "$base"' EXIT
failed=0
for formula in ${FORMULAE//,/ }; do
	file="$(git ls-files ":(glob)Formula/**/${formula##*/}.rb")"
	if [[ -z "$file" ]] || ! grep -q 'Language::Python::Virtualenv' "$file"; then
		continue
	fi
	git show "HEAD^1:$file" >"$base" 2>/dev/null || : >"$base" # a new formula has no older problems
	status=0
	report="$(env -u GH_TOKEN "$scripts/python-resources.py" check "$file" --base "$base")" || status=$?
	printf '%s\n%s\n' "$file" "$report"
	if ((status == 75)); then
		echo "::warning file=$file::Could not read the package metadata; the builds will tell."
	elif ((status != 0)); then
		sed -nE "s|^error: |::error file=$file::|p" <<<"$report"
		failed=1
	fi
done
# The event payload keeps the labels of the first attempt, so ask for the current ones, and only when it matters.
if ((failed)); then
	labels="$(gh api "repos/$GITHUB_REPOSITORY/issues/$PR_NUMBER/labels" --jq '.[].name')"
	if grep -Fxq CI-skip-python-resources <<<"$labels"; then
		echo "::warning::CI-skip-python-resources is set, so these problems do not fail the pull request."
		exit 0
	fi
fi
exit "$failed"
