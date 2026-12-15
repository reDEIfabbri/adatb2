(() => {
	const $ = (s, r = document) => r.querySelector(s);
	const $$ = (s, r = document) => [...r.querySelectorAll(s)];
	const root = document.documentElement;
	const core = globalThis.SearchCore;

	// ---------- theme ----------
	const themeBtn = $('#theme');
	const syncTheme = () => themeBtn.setAttribute('aria-pressed', String(root.dataset.theme === 'light'));
	syncTheme();
	themeBtn.addEventListener('click', () => {
		root.dataset.theme = root.dataset.theme === 'light' ? 'dark' : 'light';
		try { localStorage.setItem('adatb2-theme', root.dataset.theme); } catch {}
		syncTheme();
	});

	// ---------- off-canvas navigation ----------
	const nav = $('#primary-nav');
	const scrim = $('.scrim');
	const toggle = $('#nav-toggle');
	const small = matchMedia('(max-width: 960px)');
	const setNav = (open) => {
		nav.classList.toggle('open', open);
		nav.inert = small.matches && !open;
		$('.main').inert = small.matches && open;
		scrim.hidden = !open;
		toggle.setAttribute('aria-expanded', String(open));
	};
	setNav(false);
	small.addEventListener('change', () => setNav(false));
	for (const b of $$('[data-nav]')) b.addEventListener('click', () => {
		const open = b.dataset.nav === 'open';
		setNav(open);
		(open ? $('.close', nav) : toggle).focus();
	});

	// ---------- contents list ----------
	const toc = $('.toc');
	if (toc) {
		const wide = matchMedia('(min-width: 1280px)');
		const fit = () => { toc.open = wide.matches; };
		fit();
		wide.addEventListener('change', fit);
		const links = new Map($$('a', toc).map((a) => [decodeURIComponent(a.hash.slice(1)), a]));
		const heads = [...links.keys()].map((id) => document.getElementById(id)).filter(Boolean);
		let current = null;
		let queued = false;
		const spy = () => {
			queued = false;
			let lo = 0;
			let hi = heads.length - 1;
			while (lo < hi) {
				const mid = (lo + hi + 1) >> 1;
				if (heads[mid].getBoundingClientRect().top < 120) lo = mid; else hi = mid - 1;
			}
			const a = links.get(heads[lo]?.id);
			if (!a || a === current) return;
			current?.removeAttribute('aria-current');
			a.setAttribute('aria-current', 'true');
			current = a;
			if (wide.matches) toc.scrollTop = a.offsetTop - toc.clientHeight / 2;
		};
		addEventListener('scroll', () => { if (!queued) { queued = true; requestAnimationFrame(spy); } }, { passive: true });
		spy();
		toc.addEventListener('click', (e) => { if (e.target.closest('a') && !wide.matches) toc.open = false; });
	}

	// ---------- copy ----------
	document.addEventListener('click', async (e) => {
		const b = e.target.closest('.copy');
		if (!b) return;
		const code = $('code', b.closest('.code'));
		try {
			await navigator.clipboard.writeText(code.textContent);
			b.textContent = 'Másolva';
		} catch {
			getSelection().selectAllChildren(code);
			b.textContent = 'Kijelölve';
		}
		setTimeout(() => { b.textContent = 'Másolás'; }, 1500);
	});

	// ---------- search ----------
	const dlg = $('#search');
	const input = $('#q');
	const list = $('#results');
	const countEl = $('#count');
	const LABEL = { note: 'Jegyzet', code: 'SQL', pdf: 'PDF' };
	const LIMIT = 40;
	let index = null;
	let loading = null;
	let type = 'all';
	let active = -1;

	const load = () => (loading ??= new Promise((ok, fail) => {
		const s = document.createElement('script');
		s.src = 'assets/search-index.js';
		s.onload = () => { index = core.build(globalThis.SEARCH_DOCS); ok(); };
		s.onerror = () => { loading = null; s.remove(); fail(); };
		document.head.append(s);
	}));

	const marked = (text, terms) => {
		const out = document.createDocumentFragment();
		let at = 0;
		for (const [a, b] of core.ranges(core.fold(text), terms)) {
			out.append(text.slice(at, a));
			const m = document.createElement('mark');
			m.textContent = text.slice(a, b);
			out.append(m);
			at = b;
		}
		out.append(text.slice(at));
		return out;
	};
	const el = (tag, cls, ...kids) => {
		const n = document.createElement(tag);
		if (cls) n.className = cls;
		n.append(...kids);
		return n;
	};

	const select = (i) => {
		const items = list.children;
		items[active]?.setAttribute('aria-selected', 'false');
		active = items.length ? (i + items.length) % items.length : -1;
		const it = items[active];
		if (it) {
			it.setAttribute('aria-selected', 'true');
			it.scrollIntoView({ block: 'nearest' });
			input.setAttribute('aria-activedescendant', it.id);
		} else input.removeAttribute('aria-activedescendant');
	};

	const result = ({ doc, terms }, i) => {
		const off = core.bestOffset(doc, terms);
		let url = doc.u;
		let where = doc.p;
		if (doc.l && off >= 0) {
			const line = doc.x.slice(0, off).split('\n').length;
			url = url.replace(/#.*/, `#${doc.l}${line}`);
			where += ` · ${line}. sor`;
		}
		const from = Math.max(0, off - 50);
		const snip = (from ? '… ' : '') + doc.x.slice(from, from + 210).replace(/\s+/g, ' ').trim();
		if (doc.t !== 'pdf') url = url.replace('#', `?q=${encodeURIComponent(terms.map((t) => (t.includes(' ') ? `"${t}"` : t)).join(' '))}#`);
		const a = el('a', '', el('span', 'r-top', el('span', `badge ${doc.t}`, LABEL[doc.t]), el('strong', '', marked(doc.h, terms))), el('span', 'r-where', where), el('span', 'r-snip', marked(snip, terms)));
		a.href = url;
		a.tabIndex = -1;
		const li = el('li', '', a);
		li.id = `r${i}`;
		li.setAttribute('role', 'option');
		li.setAttribute('aria-selected', 'false');
		return li;
	};

	const render = () => {
		if (!index) return;
		const q = input.value;
		const { hits, mode } = core.search(index, q, type);
		list.replaceChildren(...hits.slice(0, LIMIT).map(result));
		list.scrollTop = 0;
		active = -1;
		countEl.textContent = !q.trim() ? '' : !hits.length ? 'Nincs találat' : `${mode === 'similar' ? 'Nincs pontos egyezés, hasonlók: ' : ''}${hits.length} találat${hits.length > LIMIT ? `, első ${LIMIT}` : ''}`;
		select(0);
	};
	const open = async (q) => {
		if (!dlg.open) dlg.showModal();
		if (q) input.value = q;
		input.focus();
		input.select();
		if (!index) countEl.textContent = 'Betöltés…';
		try { await load(); render(); } catch { countEl.textContent = 'A kereső indexe nem töltődött be.'; }
	};

	for (const b of $$('[data-search]')) b.addEventListener('click', () => open(b.dataset.search));
	input.addEventListener('input', render);
	for (const b of $$('.filters button')) b.addEventListener('click', () => {
		type = b.dataset.type;
		for (const o of $$('.filters button')) o.setAttribute('aria-pressed', String(o === b));
		render();
		input.focus();
	});
	input.addEventListener('keydown', (e) => {
		if (e.key === 'ArrowDown') select(active + 1);
		else if (e.key === 'ArrowUp') select(active - 1);
		else if (e.key === 'Enter') $('a', list.children[active] ?? list)?.click();
		else return;
		e.preventDefault();
	});
	dlg.addEventListener('click', (e) => { if (e.target === dlg || e.target.closest('[data-close]') || e.target.closest('#results a')) dlg.close(); });
	document.addEventListener('keydown', (e) => {
		const typing = /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName);
		if ((e.key === 'k' && (e.ctrlKey || e.metaKey)) || (e.key === '/' && !typing)) { e.preventDefault(); open(); }
		else if (e.key === 'Escape' && nav.classList.contains('open')) { setNav(false); toggle.focus(); }
	});
	// Warm the index once the page is idle, so the first search is instant.
	(globalThis.requestIdleCallback ?? ((f) => setTimeout(f, 800)))(() => load().catch(() => {}));

	// ---------- highlight the searched words on arrival ----------
	const q = new URLSearchParams(location.search).get('q');
	if (q && globalThis.Highlight && CSS.highlights) {
		const terms = core.parse(q);
		const found = [];
		const walk = document.createTreeWalker($('#main'), NodeFilter.SHOW_TEXT);
		while (walk.nextNode() && found.length < 3000)
			for (const [a, b] of core.ranges(core.fold(walk.currentNode.data), terms)) {
				const r = new Range();
				r.setStart(walk.currentNode, a);
				r.setEnd(walk.currentNode, b);
				found.push(r);
			}
		CSS.highlights.set('search', new Highlight(...found));
	}
})();
