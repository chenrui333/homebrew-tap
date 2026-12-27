#!/usr/bin/env bash
# A bump whose pull request could not be opened leaves its branch behind, and then every later bump to that
# version fails to push. Deletes that branch if only BrewTestBot worked on it. Fails, and says why, otherwise.
#
# Usage: autobump-orphaned-branch.sh TAP_DIRECTORY FORMULA BUMP_LOG
set -euo pipefail

tap="$1"
formula="$2"
bot=1589480+BrewTestBot@users.noreply.github.com

branch="$(sed -nE 's/^ ! \[rejected\] +([^ ]+) -> .*/\1/p' "$3" | tail -n 1)"
if [[ "$branch" != "bump-$formula-"* ]]; then
	echo "Orphaned branch: the log names no rejected branch of $formula."
	exit 1
fi
sha="$(git -C "$tap" ls-remote origin "refs/heads/$branch" | cut -f 1)"
if [[ ! "$sha" =~ ^[0-9a-f]{40}$ ]]; then
	echo "Orphaned branch: $branch is gone."
	exit 1
fi
pull_requests="$(gh pr list --repo "$GITHUB_REPOSITORY" --head "$branch" --state open --json number --jq length)"
if [[ "$pull_requests" != 0 ]]; then
	echo "Orphaned branch: an open pull request uses $branch."
	exit 1
fi
git -C "$tap" fetch --quiet --no-tags origin "$sha"
people="$(git -C "$tap" log --format='%ae%n%ce' "origin/main..$sha")"
if grep -Fvxq "$bot" <<<"${people:-$bot}"; then
	echo "Orphaned branch: $branch at $sha has commits by somebody else, so it needs a person."
	exit 1
fi

echo "Removing the orphaned branch $branch at $sha."
git -C "$tap" -c credential.helper= -c "credential.helper=!gh auth git-credential" push --quiet \
	--force-with-lease="refs/heads/$branch:$sha" origin ":refs/heads/$branch"
git -C "$tap" switch --quiet --force --detach origin/main
git -C "$tap" branch --quiet -D "$branch" 2>/dev/null || true
