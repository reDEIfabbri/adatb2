// Runs against the built index: `npm run build && npm test`.
import assert from 'node:assert/strict';
import test from 'node:test';
import './assets/search-core.js';
import './dist/assets/search-index.js';
import { highlight } from './lib/plsql.mjs';

const { build, search, fold, bestOffset } = globalThis.SearchCore;
const index = build(globalThis.SEARCH_DOCS);
const top = (q, n = 5, type) => search(index, q, type).hits.slice(0, n).map((h) => `${h.doc.p} > ${h.doc.h}`);

test('fold keeps length, so highlight offsets stay valid', () => {
	for (const s of ['Őrült ŰRLAP árvíztűrő', 'İ ß ⭐ → ﬁ']) assert.equal(fold(s).length, s.length);
	assert.equal(fold('Megszorítás ŐŰ'), 'megszoritas ou');
});
test('accents do not matter', () => assert.deepEqual(top('asszociatív tömb'), top('ASSZOCIATIV TOMB')));
test('heading hits rank first', () => {
	assert.match(top('asszociatív tömb', 1)[0], /[Aa]sszociatív tömb/);
	assert.match(top('pánikgomb', 1)[0], /Pánikgomb/);
});
test('error codes are found', () => assert.ok(search(index, 'ORA-01940').hits.length));
test('Hungarian endings fall back to the stem', () => {
	const r = search(index, 'szekvenciákkal');
	assert.equal(r.mode, 'similar');
	assert.match(r.hits[0].doc.h + r.hits[0].doc.x, /szekvenci/i);
});
test('typos fall back to close words', () => {
	const r = search(index, 'kurozr');
	assert.equal(r.mode, 'similar');
	assert.match(r.hits[0].doc.h, /kurzor/i);
});
test('every word must match', () => {
	for (const { doc } of search(index, 'listagg nézet').hits) assert.match(doc.fh + doc.fp + doc.fx, /listagg/);
});
test('type filter', () => assert.ok(search(index, 'cursor', 'code').hits.every((h) => h.doc.t === 'code')));
test('nonsense finds nothing', () => assert.equal(search(index, 'qqxxzzqqxxzz').hits.length, 0));
test('bestOffset points at a term', () => {
	const { doc, terms } = search(index, 'bulk collect', 'code').hits[0];
	assert.ok(terms.some((t) => doc.fx.startsWith(t, bestOffset(doc, terms))));
});
test('highlighter preserves the source text', () => {
	const strip = (h) => h.replace(/<[^>]+>/g, '').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
	for (const d of globalThis.SEARCH_DOCS.filter((d) => d.t === 'code')) assert.equal(strip(highlight(d.x)), d.x);
	const q = highlight("x := q'[it's]' || 'a''b'; -- c");
	assert.match(q, /<span class="t-str">q'\[it's\]'<\/span>/);
});
