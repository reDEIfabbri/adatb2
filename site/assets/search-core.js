// Search engine shared by the browser and the tests (classic script: sets globalThis.SearchCore).
(() => {
	// Length-preserving fold, so offsets in folded text are valid in the original.
	const cache = new Map();
	const foldChar = (c) => {
		let f = cache.get(c);
		if (f === undefined) {
			const l = c.toLowerCase();
			f = l.normalize('NFD')[0];
			if (f.length !== 1) f = c;
			cache.set(c, f);
		}
		return f;
	};
	const fold = (s) => {
		let out = '';
		for (let i = 0; i < s.length; i++) out += s.charCodeAt(i) < 128 ? s[i] : foldChar(s[i]);
		return out.toLowerCase();
	};

	// Hungarian <-> Oracle vocabulary: either side finds the other, ranked below literal hits.
	const SYN = [
		['megszoritas', 'constraint', 'kenyszer'], ['eljaras', 'procedure'], ['fuggveny', 'function'],
		['szekvencia', 'sequence'], ['kurzor', 'cursor'], ['nezet', 'view'], ['csomag', 'package'],
		['kivetel', 'exception'], ['zarolas', 'lock'], ['tombe', 'bulk collect'], ['jogosultsag', 'grant'],
		['elsodleges kulcs', 'primary key'], ['kulso kulcs', 'foreign key'], ['egyedi', 'unique'],
		['ciklus', 'loop'], ['tabla', 'table'], ['beszuras', 'insert'], ['torles', 'delete'],
		['modositas', 'update'], ['utemezett', 'dbms_scheduler'], ['dinamikus', 'execute immediate'],
		['asszociativ', 'index by'], ['tranzakcio', 'commit'], ['felhasznalo', 'create user'], ['sema', 'create user']
	];
	const synonyms = (t) => {
		if (t.length < 4) return [];
		const out = [];
		for (const g of SYN) if (g.some((w) => w === t)) out.push(...g.filter((w) => w !== t));
		return out;
	};

	const parse = (q) => {
		const terms = [];
		for (const m of fold(q).matchAll(/"([^"]+)"|(\S+)/g)) {
			const t = (m[1] ?? m[2]).replace(/^"|"$/g, '').trim();
			if (t && !terms.includes(t)) terms.push(t);
		}
		return terms.slice(0, 8);
	};

	const isWord = (c) => c !== undefined && /[a-z0-9_$#]/.test(c);
	const WEIGHT = { note: 1.25, code: 1, pdf: 0.8 };

	function build(docs) {
		return docs.map((d) => ({ ...d, fh: fold(d.h), fp: fold(d.p), fx: fold(d.x) }));
	}

	function count(text, t, max = 12) {
		let n = 0;
		for (let i = text.indexOf(t); i >= 0 && n < max; i = text.indexOf(t, i + t.length)) n++;
		return n;
	}

	function scoreTerm(d, t) {
		let s = 0;
		const h = d.fh.indexOf(t);
		if (h >= 0) s += isWord(d.fh[h - 1]) ? 14 : isWord(d.fh[h + t.length]) ? 26 : 34;
		if (d.fp.includes(t)) s += 5;
		const n = count(d.fx, t);
		if (n) {
			s += 4 + 3 * Math.log2(1 + n);
			const i = d.fx.indexOf(t);
			if (!isWord(d.fx[i - 1])) s += 3;
		}
		return s;
	}

	function run(index, groups, phrase) {
		const hits = [];
		for (const d of index) {
			let score = 0;
			const used = [];
			for (const g of groups) {
				let best = 0;
				let term = '';
				for (const v of g) {
					const s = scoreTerm(d, v.t) * v.w;
					if (s > best) { best = s; term = v.t; }
				}
				if (!best) { score = 0; break; }
				score += best;
				used.push(term);
			}
			if (!score) continue;
			if (groups.length > 1 && phrase) {
				if (d.fh.includes(phrase)) score += 60;
				else if (d.fx.includes(phrase)) score += 25;
			}
			hits.push({ doc: d, score: score * (WEIGHT[d.t] ?? 1), terms: used });
		}
		return hits.sort((a, b) => b.score - a.score);
	}

	// Damerau-Levenshtein (adjacent swaps count as one edit), bounded by `max`.
	function distance(a, b, max) {
		if (Math.abs(a.length - b.length) > max) return max + 1;
		let pp = [];
		let p = Array.from({ length: b.length + 1 }, (_, i) => i);
		for (let i = 1; i <= a.length; i++) {
			const c = [i];
			let low = i;
			for (let j = 1; j <= b.length; j++) {
				let v = Math.min(p[j] + 1, c[j - 1] + 1, p[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
				if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) v = Math.min(v, pp[j - 2] + 1);
				c[j] = v;
				if (v < low) low = v;
			}
			if (low > max) return max + 1;
			pp = p;
			p = c;
		}
		return p[b.length];
	}

	let vocabFor = null;
	let vocab = null;
	function vocabulary(index) {
		if (vocabFor === index) return vocab;
		vocab = new Map();
		for (const d of index)
			for (const w of `${d.fh} ${d.fx}`.match(/[a-z][a-z0-9_]{3,}/g) ?? []) vocab.set(w, (vocab.get(w) ?? 0) + 1);
		vocabFor = index;
		return vocab;
	}
	function nearest(index, t) {
		const max = t.length >= 8 ? 2 : 1;
		return [...vocabulary(index)]
			.map(([w, n]) => ({ w, n, d: distance(t, w, max) }))
			.filter((x) => x.d <= max)
			.sort((a, b) => a.d - b.d || b.n - a.n)
			.slice(0, 3)
			.map((x) => x.w);
	}

	/** @returns {{hits: {doc, score, terms}[], mode: 'exact'|'similar'}} */
	function search(index, query, type = 'all') {
		const terms = parse(query);
		if (!terms.length) return { hits: [], mode: 'exact' };
		const phrase = terms.join(' ');
		const only = (hits) => (type === 'all' ? hits : hits.filter((h) => h.doc.t === type));

		const strict = terms.map((t) => [{ t, w: 1 }, ...synonyms(t).map((s) => ({ t: s, w: 0.5 }))]);
		const hits = only(run(index, strict, phrase));
		if (hits.length) return { hits, mode: 'exact' };

		// Nothing: drop Hungarian endings ("kurzorokkal" -> "kurzor"), then try close spellings.
		const known = (t) => index.some((d) => d.fx.includes(t) || d.fh.includes(t));
		const loose = strict.map((g, i) => {
			const t = terms[i];
			if (known(t)) return g;
			for (let cut = 1; cut <= 5 && t.length - cut >= 5; cut++) {
				const stem = t.slice(0, -cut);
				if (known(stem)) return [...g, { t: stem, w: 0.7 }, ...synonyms(stem).map((s) => ({ t: s, w: 0.4 }))];
			}
			return t.length >= 4 ? [...g, ...nearest(index, t).map((w, k) => ({ t: w, w: 0.6 - k * 0.1 }))] : g;
		});
		return { hits: only(run(index, loose, '')), mode: 'similar' };
	}

	/** Offset in doc text around which the most distinct terms occur. */
	function bestOffset(doc, terms, span = 160) {
		const pos = [];
		terms.forEach((t, k) => {
			let n = 0;
			for (let i = doc.fx.indexOf(t); i >= 0 && n < 60; i = doc.fx.indexOf(t, i + t.length), n++) pos.push([i, k]);
		});
		pos.sort((a, b) => a[0] - b[0]);
		let best = -1;
		let most = 0;
		for (let i = 0; i < pos.length; i++) {
			const seen = new Set();
			for (let j = i; j < pos.length && pos[j][0] - pos[i][0] < span; j++) seen.add(pos[j][1]);
			if (seen.size > most) { most = seen.size; best = pos[i][0]; }
		}
		return best;
	}

	/** Merged [start, end) ranges of every term in folded text. */
	function ranges(folded, terms) {
		const r = [];
		for (const t of terms) for (let i = folded.indexOf(t); i >= 0; i = folded.indexOf(t, i + t.length)) r.push([i, i + t.length]);
		r.sort((a, b) => a[0] - b[0]);
		const out = [];
		for (const x of r) {
			const last = out[out.length - 1];
			if (last && x[0] <= last[1]) last[1] = Math.max(last[1], x[1]);
			else out.push([...x]);
		}
		return out;
	}

	globalThis.SearchCore = { fold, parse, build, search, bestOffset, ranges };
})();
