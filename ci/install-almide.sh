#!/bin/sh
# Puts the Almide release ci/parts.sh names into DIR, its checksum compared first. Linux.
#
#   ci/install-almide.sh DIR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
. "$here/parts.sh"
dir=$1
name="almide-linux-$(uname -m).tar.gz"
from="https://github.com/almide/almide/releases/download/$ALMIDE_VERSION"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 -o "$tmp/$name" "$from/$name"
curl -fsSL --retry 3 -o "$tmp/sums" "$from/almide-checksums.sha256"
(cd "$tmp" && grep " $name\$" sums | sha256sum -c -)
mkdir -p "$dir" "$tmp/out"
tar xzf "$tmp/$name" -C "$tmp/out"
install -m 0755 "$tmp/out/${name%.tar.gz}/almide" "$dir/almide"
"$dir/almide" --version
