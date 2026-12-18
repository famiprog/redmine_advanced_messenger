#!/bin/sh
# Tags the last commit with the version from init.rb (e.g. v0.9.2) and pushes the tag, after confirmation.
. "$(dirname "$0")/_env.sh"
printf "Create tag v$V on $(git log -1 --oneline) and push it? [y/N] "; read A; [ "$A" = y ] || exit 1
git tag "v$V" && git push origin "v$V"
