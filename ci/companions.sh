#!/bin/sh
# Builds golemide and hew at the commits ci/parts.sh names, into DIR. What follows DIR is
# passed to `almide build`.
#
#   ci/companions.sh DIR [--release --target linux-musl]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
. "$here/parts.sh"
mkdir -p "$1"
dir=$(cd "$1" && pwd)
shift
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for part in "golemide $GOLEMIDE_COMMIT" "hew $HEW_COMMIT"; do
  name=${part% *}
  git init -q "$tmp/$name"
  git -C "$tmp/$name" fetch -q --depth 1 "https://github.com/O6lvl4/$name" "${part#* }"
  git -C "$tmp/$name" checkout -q FETCH_HEAD
  (cd "$tmp/$name" && "${ALMIDE:-almide}" build src/main.almd "$@" -o "$dir/$name")
done
