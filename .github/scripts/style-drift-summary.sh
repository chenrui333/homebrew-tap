#!/usr/bin/env bash

# Render the offenses in a `brew style` log as Markdown counts per cop and per file.
# Usage: style-drift-summary.sh <brew-style-log> <brew-style-exit-status>

set -euo pipefail

log="$1"
status="$2"

# RuboCop's clang format: `<file>:<line>:<column>: <severity>: [Correctable] <Cop/Name>: <message>`,
# colored with ANSI escapes on GitHub Actions.
offenses="$(awk '
  { gsub(/\033\[[0-9;]*m/, "") }
  match($0, /^[^ ]+\.rb:[0-9]+:[0-9]+: [A-Z]: /) {
    file = $1
    sub(/:[0-9]+:[0-9]+:$/, "", file)
    cop = substr($0, RLENGTH + 1)
    sub(/^\[[A-Za-z]+\] /, "", cop)
    sub(/: .*/, "", cop)
    print cop "\t" file
  }
' "$log")"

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
	exit 0
fi

total="$(wc -l <<<"$offenses" | tr -d ' ')"
files="$(cut -f2 <<<"$offenses" | LC_ALL=C sort -u | wc -l | tr -d ' ')"
echo "**$total** offenses in **$files** files (\`brew style\` exit status $status)."
echo
echo "### Offenses per cop"
echo
counts 1 Cop
echo
echo "### Offenses per file"
echo
counts 2 File
