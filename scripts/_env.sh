# Sourced by the other scripts: stop on error, go to the repo root, V = version from init.rb.
set -e; cd "$(dirname "$0")/.."; V=$(sed -nE "s/^ *version '(.*)'.*/\1/p" init.rb)
