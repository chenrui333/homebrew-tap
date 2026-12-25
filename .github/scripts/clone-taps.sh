#!/bin/bash
# Clones official taps without their history: 13 MB instead of 1.3 GB for homebrew/core, which took
# macOS jobs about five minutes. Use it after setup-homebrew, because `brew update` rejects such clones.
set -euo pipefail

for tap in "$@"; do
  path="$(brew --repository "$tap")"
  for delay in 10 30 60 fail; do
    rm -rf "$path"
    git clone --depth=1 "https://github.com/Homebrew/homebrew-${tap#homebrew/}" "$path" && break
    if [[ "$delay" == fail ]]; then
      echo "::error::Could not clone $tap."
      exit 1
    fi
    sleep "$delay"
  done
done
