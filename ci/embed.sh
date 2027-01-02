#!/bin/sh
# Builds comide's loop for a JS host (src/embed.almd) and runs it in one: build/comide-core.wasm
# with the .js and .d.ts Almide writes beside it. No model is called.
#
#   ci/embed.sh [ALMIDE]
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
"${1:-almide}" build src/embed.almd --target wasm --host js -o build/comide-core.wasm
cp build/comide-core.js build/comide-core.mjs
node --input-type=module - <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
const wasm = new WebAssembly.Module(readFileSync('build/comide-core.wasm'));
// Nothing of the host's but what a program needs to print and to end.
const asks = [...new Set(WebAssembly.Module.imports(wasm).map((i) => i.name))];
assert.deepEqual(asks.filter((n) => /path|sock|http|proc_exec|fd_read|environ/.test(n)), [], `it asks the host for ${asks}`);
const { init, next } = await import(pathToFileURL('build/comide-core.mjs'));
await init(wasm);
const say = (state, event) => JSON.parse(next(state, JSON.stringify(event)));
const long = '長い結果🌱'.repeat(5000);
let o = say('', { type: 'start', system: 'S', user: '質問', tools: [{ name: 'find', description: 'd', parameters: { type: 'object' } }], max_calls: 9, max_chars: 1e6 });
for (let i = 0; i < 9; i++) {
  assert.equal(o.do, 'ask');
  o = say(o.state, { type: 'reply', calls: [{ id: `c${i}`, name: 'find', arguments: JSON.stringify({ q: `語${i}` }) }] });
  assert.deepEqual(o.calls, [{ id: `c${i}`, name: 'find', args: { q: `語${i}` } }]);
  o = say(o.state, { type: 'results', results: [{ id: `c${i}`, text: long }] });
}
assert.equal(o.tools.length, 0);
assert.equal(o.messages.find((m) => m.tool_call_id === 'c8').content, long);
o = say(o.state, { type: 'reply', content: 'できました' });
assert.deepEqual([o.do, o.text], ['answer', 'できました']);
JS
rm build/comide-core.mjs
echo "ok: the loop runs in a JS host ($(wc -c < build/comide-core.wasm | tr -d ' ') bytes)"
