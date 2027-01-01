#!/bin/sh
# The packed comide, started where nothing was built: it reads and edits a file with the
# golemide and hew beside it, the model stood in for by replies written by hand
# (talk.almd, COMIDE_FAKE). Needs only sh, bash, tar and grep.
#
#   ci/packed-check.sh comide-linux-ARCH.tar.gz
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
tar xzf "$1" -C "$tmp"
PATH="$(echo "$tmp"/comide-linux-*):$PATH"; export PATH
mkdir "$tmp/p" "$tmp/fake" "$tmp/home"
printf '# Rooms\n\nA room is held for 2 hours.\n' > "$tmp/p/spec.md"
say() { printf '%s' "$2" > "$tmp/fake/reply-$1.json"; }
say 1 '{"content": "{\"analysis\": \"a\", \"plan\": \"p\", \"commands\": [{\"tool\": \"read\", \"args\": {\"path\": \"spec.md\"}}, {\"tool\": \"edit\", \"args\": {\"path\": \"spec.md\", \"old\": \"2 hours\", \"new\": \"3 hours\"}}, {\"command\": \"cat spec.md\"}]}"}'
say 2 '{"content": "{\"analysis\": \"Three hours now.\", \"plan\": \"p\", \"commands\": [], \"task_complete\": true}"}'
cp "$tmp/fake/reply-2.json" "$tmp/fake/reply-3.json"
comide --version
golemide --version
HOME="$tmp/home" LOCAL_BASE_URL=http://127.0.0.1:9/v1 LOCAL_API_KEY=none COMIDE_FAKE="$tmp/fake" \
  comide run "three hours" --events --yes --model local:stand-in --root "$tmp/p" > "$tmp/out" 2> "$tmp/err" || { cat "$tmp/out" "$tmp/err"; exit 1; }
cat "$tmp/out"
grep -q "held for 3 hours" "$tmp/p/spec.md"
grep -q '"tool":"read","ran":true,"failed":false' "$tmp/out"
grep -q '"type":"answer","text":"Three hours now."' "$tmp/out"
grep -q '"why":"answered"' "$tmp/out"
echo "ok: the packed comide reads, edits, runs a command and answers"
