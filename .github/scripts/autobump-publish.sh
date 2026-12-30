#!/usr/bin/env bash
# Opens the pull request for a formula that `brew bump --write-pr-to` prepared, or opens nothing and says why.
# autobump-release-guard.js first checks that upstream really released the version after ours. python-resources.py
# then checks and repairs the resources of a Python formula. Prints the pull request's URL on its own line.
#
# Usage: autobump-publish.sh TAP_DIRECTORY PROPOSAL.json
set -euo pipefail

tap="$1"
proposal="$2"
scripts="$(cd "$(dirname "$0")" && pwd)"

name="$(jq -er '.formulae | keys | if length == 1 then .[0] else error("expected one formula") end' "$proposal")"
title="$(jq -er .title "$proposal")"
branch="bump-$name-$(jq -er .version "$proposal")"
file="$(git -C "$tap" ls-files --error-unmatch ":(glob)Formula/**/$name.rb")"
if [[ "$(jq -er .base "$proposal")" != "$(git -C "$tap" rev-parse HEAD)" ]]; then
	echo "The tap changed while brew prepared $title."
	exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cp "$tap/$file" "$work/old.rb"
jq -j --arg name "$name" '.formulae[$name]' "$proposal" >"$work/new.rb"
cp "$work/new.rb" "$work/repaired.rb"

# Runs a check that prints its reasons, and stops if it fails. Status 75 means that it could not ask upstream.
check() {
	local subject="$1" status=0
	shift
	"$@" >"$work/report" || status=$?
	if ((status == 75)); then
		cat "$work/report"
		exit 1
	elif ((status != 0)); then
		sed "s/^/$subject of $title need a person: /" "$work/report"
		exit 1
	fi
}

check "Release dates" env -u HOMEBREW_GITHUB_API_TOKEN GH_TOKEN="$ACTIONS_TOKEN" \
	node "$scripts/autobump-release-guard.js" "$work/old.rb" "$work/new.rb" "$(jq -er .version "$proposal")"

# brew rebuilds Python resources from the runtime dependencies alone, so the build tools can be missing or wrong.
# Repair them before a pull request exists: a broken one costs four builds.
if grep -q 'Language::Python::Virtualenv' "$tap/$file"; then
	# Only reads metadata, but it handles files from PyPI: keep the tokens away from it.
	check "Python resources" env -u GH_TOKEN -u HOMEBREW_GITHUB_API_TOKEN -u ACTIONS_TOKEN \
		python3 "$scripts/python-resources.py" repair "$work/repaired.rb" --base "$work/old.rb"
	sed 's/^/Python resources: /' "$work/report"
fi

cp "$work/repaired.rb" "$tap/$file"
if ! cmp -s "$work/new.rb" "$work/repaired.rb"; then
	brew audit --formula "chenrui333/tap/$name" # brew audited the formula before the repair
fi

git -C "$tap" switch --no-track --force-create "$branch"
git -C "$tap" commit --quiet --message="$title" -- "$file"
sha="$(git -C "$tap" rev-parse HEAD)"
push=(git -C "$tap" -c credential.helper= -c "credential.helper=!gh auth git-credential" push)
"${push[@]}" origin "$branch:refs/heads/$branch"
jq -j .body "$proposal" >"$work/body"
if ! gh pr create --repo "$GITHUB_REPOSITORY" --base main --head "$branch" --title "$title" --body-file "$work/body"; then
	# The answer can get lost after GitHub created the pull request, and deleting its branch would close it.
	if ! url="$(gh pr list --repo "$GITHUB_REPOSITORY" --head "$branch" --state open --json url --jq '.[].url')"; then
		echo "Could not tell whether $branch has a pull request, so it stays."
		exit 1
	fi
	if [[ -z "$url" ]]; then
		# A branch without a pull request would block every later bump to this version.
		"${push[@]}" --force-with-lease="refs/heads/$branch:$sha" origin ":refs/heads/$branch"
		exit 1
	fi
	echo "$url"
fi
