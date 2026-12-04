#!/usr/bin/env bash

# Render the offenses in a `brew style` log as Markdown counts per cop and per file.
# Usage: style-drift-summary.sh <brew-style-log> <brew-style-exit-status>
# Exits 0 when `brew style` passed, 1 when offenses are all that failed it, and 2 when it failed
# for another reason: it did not finish inspecting, or RuboCop reported its own errors.

set -euo pipefail

log="$1"
status="$2"

# GitHub Actions colors the log with ANSI escapes.
plain="$(sed $'s/\033\\[[0-9;]*m//g' "$log")"

# RuboCop's clang format: `<file>:<line>:<column>: <severity>: [Correctable] <Cop/Name>: <message>`.
offenses="$(awk '
  match($0, /^[^ ]+\.rb:[0-9]+:[0-9]+: [A-Z]: /) {
    file = $1
    sub(/:[0-9]+:[0-9]+:$/, "", file)
    cop = substr($0, RLENGTH + 1)
    sub(/^\[[A-Za-z]+\] /, "", cop)
    sub(/: .*/, "", cop)
    print cop "\t" file
  }
' <<<"$plain")"

if [[ "$status" == 0 ]]; then
	result=0
elif [[ -n "$offenses" ]] && grep -Eq '^[0-9]+ files? inspected, ' <<<"$plain" &&
	! grep -Eq '^[0-9]+ errors? occurred:' <<<"$plain"; then
	result=1
else
	result=2
fi

counts() {
	echo "| $2 | Offenses |"
	echo "| --- | ---: |"
	cut -f"$1" <<<"$offenses" | LC_ALL=C sort | uniq -c | LC_ALL=C sort -k1,1nr -k2,2 |
		awk '{ printf("| `%s` | %d |\n", $2, $1) }'
}

echo "## brew style drift"
echo

if [[ -z "$offenses" ]]; then
	if [[ "$status" == 0 ]]; then
		echo "No \`brew style\` offenses in \`Formula\` or \`Casks\`."
	else
		echo "\`brew style\` exited with status $status without reporting an offense; see the job log."
	fi
	exit "$result"
fi

total="$(wc -l <<<"$offenses" | tr -d ' ')"
files="$(cut -f2 <<<"$offenses" | LC_ALL=C sort -u | wc -l | tr -d ' ')"
echo "**$total** offenses in **$files** files (\`brew style\` exit status $status)."
if [[ "$result" == 2 ]]; then
	echo
	echo "\`brew style\` also failed for a reason other than these offenses; see the job log."
fi
echo
echo "### Offenses per cop"
echo
counts 1 Cop
echo
echo "### Offenses per file"
echo
counts 2 File
exit "$result"
