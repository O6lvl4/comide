#!/bin/sh
# Packs comide for Linux: comide, and the golemide and hew it edits and reads with, as
# static (musl) binaries that start on any Linux of this machine's architecture.
#
#   ci/package.sh OUT     OUT/comide-linux-ARCH.tar.gz and its .sha256
#
# Needs Almide (ALMIDE, or on PATH), musl-gcc, and Rust's musl target.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$1"
out=$(cd "$1" && pwd)
name="comide-linux-$(uname -m)"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
dir="$tmp/$name"
mkdir "$dir"
cd "$here"
# --target-cpu portable: a release build is otherwise for AVX2, which not every host has.
set -- --release --target linux-musl --target-cpu portable
"${ALMIDE:-almide}" build src/main.almd "$@" -o "$dir/comide"
ci/companions.sh "$dir" "$@"
for bin in comide golemide hew; do
  if ldd "$dir/$bin" > /dev/null 2>&1 && ! ldd "$dir/$bin" 2>&1 | grep -q "statically linked"; then
    echo "$bin is not static:" >&2; ldd "$dir/$bin" >&2; exit 1
  fi
done
cp LICENSE* README.md "$dir/"
{ echo "comide $(git rev-parse HEAD)"; grep = ci/parts.sh; } > "$dir/SOURCES"
tar czf "$out/$name.tar.gz" -C "$tmp" "$name"
(cd "$out" && sha256sum "$name.tar.gz" > "$name.tar.gz.sha256")
ls -l "$dir" "$out"
