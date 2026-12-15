// Static site generator: repo notes, SQL files and PDFs -> dist/. Only git-tracked files are published.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import MarkdownIt from 'markdown-it';
import { esc, highlight } from './lib/plsql.mjs';

const SITE = import.meta.dirname;
const ROOT = path.dirname(SITE);
const DIST = path.join(SITE, 'dist');
const REPO = 'https://github.com/reDEIfabbri/adatb2';
const BLOB = `${REPO}/blob/main/`;

const NOTES = [
	{ file: 'OsszetettPotZH.md', out: 'potzh', nav: 'PótZH segédlet', icon: 'zap', desc: 'Összetett gyorssegédlet: ZH1 + ZH2 + ZH3 minták, kidolgozott ZH-k, hibaüzenetek.' },
	{ file: 'ZHjegyzet.md', out: 'sql-jegyzet', nav: 'SQL jegyzet', icon: 'database', desc: 'Sémák, táblák, lekérdezések, függvények, ZH1 megoldókulcsok.' },
	{ file: 'zh2/zh2_felkeszito.md', out: 'plsql', nav: 'PL/SQL tudásbázis', icon: 'terminal', desc: 'Blokkok, kurzorok, csomagok, kollekciók – a ZH2 teljes anyaga.' },
	{ file: 'zh2/proba_zh_fogalmak.md', out: 'fogalomtar', nav: 'Fogalomtár', icon: 'layers', desc: 'PL/SQL fogalmak röviden, példákkal.' },
	{ file: 'zh1_pot_felkeszito.md', out: 'zh1-pot', nav: 'ZH1 pót felkészítő', icon: 'check', desc: 'A ZH1 pót feladatsora lépésről lépésre, magyarázatokkal.' },
	{ file: 'Adatbazisok2.md', out: 'eloadas', nav: 'Előadásjegyzet', icon: 'book', desc: 'Oracle architektúra, SQL alapok, tranzakciók, objektumok.' }
];
/** Repo-relative path -> remark shown above that file's code. */
const CODE_REMARKS = Object.fromEntries(
	['2.sql', '4.sql'].map((f) => [
		`class_materials/zh_pot/zh/${f}`,
		'Saját beadott megoldás, hibákkal. A javított változat: <a href="potzh.html#d8">D8 – PótZH</a>.'
	])
);
const CODE_EXT = new Set(['.sql', '.fnc', '.prc', '.tst', '.tps', '.typ', '.pck', '.pdc']);
// Not published: lecture slides (remove the first pattern to bring them back), company intro,
// image-only scan, and PDF exports of notes that have their own page.
const PDF_SKIP = [/\/\d\d_oracle_adatbazis/, /00_cégbemutató/, /követelmény/, /^ZHjegyzet\.pdf$/, /proba_zh_fogalmak\.pdf$/];

const ICONS = {
	home: 'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z',
	database: 'M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3-3.6 3-8 3-8-1.3-8-3zM4 6v12c0 1.7 3.6 3 8 3s8-1.3 8-3V6M4 12c0 1.7 3.6 3 8 3s8-1.3 8-3',
	terminal: 'M4 5h16v14H4zM8 10l3 2-3 2M13 15h3',
	zap: 'M13 2 4 14h7l-1 8 9-12h-7z',
	layers: 'M12 3 2 8l10 5 10-5zM2 13l10 5 10-5M2 17.5l10 5 10-5',
	check: 'M4 12.5 9 17.5 20 6.5',
	book: 'M4 4h6a2 2 0 0 1 2 2v14a2 2 0 0 0-2-2H4zM20 4h-6a2 2 0 0 0-2 2v14a2 2 0 0 1 2-2h6z',
	file: 'M6 3h8l5 5v13H6zM14 3v5h5',
	search: 'M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM21 21l-5-5',
	alert: 'M12 3 2 20h20zM12 10v4M12 17h.01',
	clock: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2',
	external: 'M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5',
	sun: 'M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4',
	menu: 'M4 6h16M4 12h16M4 18h16',
	x: 'M6 6l12 12M18 6 6 18'
};
const icon = (n, size = 17) => `<svg class="icon" viewBox="0 0 24 24" width="${size}" height="${size}" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="${ICONS[n]}"/></svg>`;

const warnings = [];
const index = []; // {t: note|code|pdf, p: page, h: heading, u: url, x: text, l?: line anchor prefix}
const slugify = (s) => s.normalize('NFD').replace(/\p{M}/gu, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
const read = (f) => fs.readFileSync(path.join(ROOT, f));
const decode = (buf) => {
	let s;
	try { s = new TextDecoder('utf-8', { fatal: true }).decode(buf); } catch { s = new TextDecoder('windows-1250').decode(buf); }
	return s.replace(/^﻿/, '').replace(/\r\n?/g, '\n').normalize('NFC');
};
const hash = (f) => createHash('sha1').update(read(f)).digest('hex');

const tracked = execFileSync('git', ['ls-files', '-z'], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 26 })
	.split('\0').filter((f) => f && !f.startsWith('site/') && fs.existsSync(path.join(ROOT, f)));

// ---------- plan outputs first, so links can be resolved while rendering ----------
const byNatural = (a, b) => a.localeCompare(b, 'hu', { numeric: true });
const noteByFile = new Map(NOTES.map((n) => [n.file, n]));

const folderTitle = (dir) => {
	if (dir === '.') return 'init.sql (ZH2)';
	const g = dir.match(/Gyakorlat-\d+(?: \((\d+)\))?$/);
	if (g) return g[1] ? `Gyakorlat (${g[1]})` : 'Gyakorlat';
	const known = { class_work: 'Órai munka', zh2: 'ZH2 megoldás', 'class_materials/zh3': 'ZH3', 'class_materials/zh_pot': 'PótZH – adatok', 'class_materials/zh_pot/zh': 'PótZH – beadott' };
	return known[dir] ?? path.basename(dir).replace(/-\d{8}$/, '').replace(/^zh(\d)_pr.*$/, 'ZH$1 próba');
};
const folders = new Map();
for (const f of tracked.filter((f) => CODE_EXT.has(path.extname(f)))) {
	const dir = path.dirname(f);
	if (!folders.has(dir)) folders.set(dir, { dir, title: folderTitle(dir), out: `kod-${slugify(dir) || 'gyoker'}`, files: [] });
	folders.get(dir).files.push(f);
}
const isPractice = (d) => /Gyakorlat|class_work/.test(d.dir);
const folderList = [...folders.values()].sort((a, b) => isPractice(b) - isPractice(a) || byNatural(a.title, b.title));
const codeUrl = new Map();
for (const d of folderList) {
	d.files.sort(byNatural);
	d.files.forEach((f, i) => codeUrl.set(f, { page: `${d.out}.html`, id: `f${i + 1}` }));
}

const pdfs = [];
const pdfUrl = new Map();
{
	const seen = new Map();
	for (const f of tracked.filter((f) => f.endsWith('.pdf') && !PDF_SKIP.some((r) => r.test(f.normalize('NFC')))).sort((a, b) => b.startsWith('class_materials/') - a.startsWith('class_materials/') || byNatural(a, b))) {
		const h = hash(f);
		if (!seen.has(h)) {
			const p = { file: f, url: `pdf/${slugify(f.replace(/^class_materials\//, '').replace(/\.pdf$/, ''))}.pdf` };
			seen.set(h, p);
			pdfs.push(p);
		}
		pdfUrl.set(f, seen.get(h).url);
	}
}

// ---------- markdown ----------
const ghSlug = (s) => s.trim().toLowerCase().replace(/[^\p{L}\p{N}\p{M}\s_-]/gu, '').replace(/\s/g, '-');
const copied = new Map();
const media = (file) => {
	const out = `media/${slugify(path.basename(file, path.extname(file)))}${path.extname(file)}`;
	copied.set(file, out);
	return out;
};

function resolveHref(href, from) {
	if (/^(https?:|mailto:|#)/.test(href)) return href;
	const [raw, frag = ''] = href.split('#');
	const target = path.posix.normalize(path.posix.join(path.posix.dirname(from), decodeURIComponent(raw)));
	if (noteByFile.has(target)) return `${noteByFile.get(target).out}.html${frag ? `#${frag}` : ''}`;
	if (codeUrl.has(target)) {
		const { page, id } = codeUrl.get(target);
		const line = frag.match(/^L(\d+)/);
		return `${page}#${id}${line ? `-L${line[1]}` : ''}`;
	}
	if (pdfUrl.has(target)) return pdfUrl.get(target);
	if (!fs.existsSync(path.join(ROOT, target))) warnings.push(`${from}: missing link target ${href}`);
	return BLOB + encodeURI(target) + (frag ? `#${frag}` : '');
}
function resolveImg(src, from) {
	const wiki = src.match(/^https:\/\/commons\.wikimedia\.org\/wiki\/File:([^#?]+)/);
	if (wiki) return `https://commons.wikimedia.org/wiki/Special:FilePath/${wiki[1]}`;
	if (src.startsWith('/en/database/')) return `https://docs.oracle.com${src}`;
	if (/^https?:/.test(src)) return src;
	const target = path.posix.normalize(path.posix.join(path.posix.dirname(from), decodeURIComponent(src)));
	if (!fs.existsSync(path.join(ROOT, target))) { warnings.push(`${from}: missing image ${src}`); return src; }
	return media(target);
}

const codeBlock = (code, lang) =>
	`<div class="code frame"><div class="code-bar"><span>${esc(lang || 'szöveg')}</span><button type="button" class="copy">Másolás</button></div><pre tabindex="0"><code>${
		/^(sql|plsql|pl\/sql|oracle)$/i.test(lang) ? highlight(code) : esc(code)
	}</code></pre></div>`;

const plain = (tok) => (tok.children ?? []).map((c) => (c.type === 'html_inline' ? '' : c.type === 'softbreak' || c.type === 'hardbreak' ? ' ' : c.type === 'image' ? c.content : c.content)).join('');

function renderNote(note) {
	const md = new MarkdownIt({ html: true, linkify: true });
	// Only the two harmless tags used in the notes pass through; anything else shows as text.
	const safeHtml = (s) => s.replace(/<[^>]*>?/g, (t) => (/^<a id="[\w-]+">$|^<\/a>$|^<br\s*\/?>$/i.test(t) ? t : /^<!--/.test(t) ? '' : esc(t)));
	md.renderer.rules.html_inline = (t, i) => safeHtml(t[i].content);
	md.renderer.rules.html_block = (t, i) => safeHtml(t[i].content);
	md.renderer.rules.fence = (t, i) => codeBlock(t[i].content.replace(/\n$/, ''), t[i].info.trim().split(/\s+/)[0]);
	md.renderer.rules.code_block = (t, i) => codeBlock(t[i].content.replace(/\n$/, ''), '');
	md.renderer.rules.table_open = () => '<div class="table" tabindex="0"><table>';
	md.renderer.rules.table_close = () => '</table></div>';

	const tokens = md.parse(decode(read(note.file)), {});
	const toc = [];
	const used = new Map();
	const url = `${note.out}.html`;
	let title = note.nav;
	let section = { t: 'note', p: note.nav, h: note.nav, u: url, x: '' };
	const flush = () => { section.x = section.x.trim(); if (section.x || section.h !== note.nav) index.push(section); };
	let pending = null;
	let sawTitle = false;

	for (let i = 0; i < tokens.length; i++) {
		const tok = tokens[i];
		if (tok.type === 'paragraph_open') {
			const a = tokens[i + 1].content.match(/^<a id="([\w-]+)"><\/a>$/);
			if (a) { pending = a[1]; tokens.splice(i, 3); i--; continue; }
		}
		if (tok.type === 'heading_open') {
			const inline = tokens[i + 1];
			const text = plain(inline).trim();
			let slug = ghSlug(text);
			const n = used.get(slug) ?? 0;
			used.set(slug, n + 1);
			if (n) slug += `-${n}`;
			const id = pending ?? slug;
			const level = Number(tok.tag[1]);
			if (!sawTitle && level === 1) {
				// The first H1 becomes the page header.
				sawTitle = true;
				title = text;
				tokens.splice(i, 3);
				i--;
				pending = null;
				continue;
			}
			tok.attrSet('id', id);
			if (pending) inline.children.unshift(Object.assign(new inline.constructor('html_inline', '', 0), { content: '' }));
			const alias = pending && pending !== slug ? slug : null;
			tok.meta = { alias };
			pending = null;
			flush();
			section = { t: 'note', p: note.nav, h: text, u: `${url}#${id}`, x: '' };
			toc.push({ level, text, id });
			i += 1;
			continue;
		}
		if (pending && tok.nesting === 1) { tok.attrSet('id', pending); pending = null; }
		if (tok.type === 'inline') section.x += plain(tok) + '\n';
		else if (tok.type === 'fence' || tok.type === 'code_block') section.x += tok.content + '\n';
	}
	flush();

	for (const tok of tokens) {
		for (const c of tok.children ?? []) {
			if (c.type === 'link_open') {
				const href = resolveHref(c.attrGet('href'), note.file);
				c.attrSet('href', href);
				if (/^https?:/.test(href)) c.attrSet('rel', 'noopener');
			}
			if (c.type === 'image') { c.attrSet('src', resolveImg(c.attrGet('src'), note.file)); c.attrSet('loading', 'lazy'); }
		}
	}
	md.renderer.rules.heading_open = (t, i, o, e, self) => self.renderToken(t, i, o) + (t[i].meta?.alias ? `<span id="${esc(t[i].meta.alias)}"></span>` : '');
	md.renderer.rules.heading_close = (t, i) => {
		const open = t[i - 2];
		return `<a class="anchor" href="#${esc(encodeURI(open.attrGet('id')))}" aria-label="Hivatkozás erre a részre">#</a></${t[i].tag}>\n`;
	};
	const html = md.renderer.render(tokens, md.options, {})
		.replace(/<li>(<p>)?\[([ xX])\] /g, (_, p = '', x) => `<li class="task">${p}<span class="box${x === ' ' ? '' : ' on'}" aria-hidden="true"></span>`);
	return { title, html, toc };
}

// ---------- page shell ----------
const NAV = [
	['Jegyzetek', NOTES.map((n) => ({ href: `${n.out}.html`, title: n.nav, icon: n.icon }))],
	['Források', [
		{ href: 'kod.html', title: 'SQL fájlok', icon: 'terminal' },
		{ href: 'pdf.html', title: 'PDF-ek', icon: 'file' }
	]]
];
const navHtml = (active) => `
<nav id="primary-nav" class="sidebar" aria-label="Fő navigáció">
	<div class="brand-row"><a class="brand" href="index.html"><img src="assets/favicon.svg" width="34" height="34" alt=""><span class="brand-text"><strong>ADATB2</strong><span>Oracle jegyzetek</span></span></a>
	<button class="icon-btn close" type="button" aria-label="Menü bezárása" data-nav="close">${icon('x')}</button></div>
	<div class="hazard" aria-hidden="true"></div>
	${NAV.map(([label, items], i) => `<div class="group"><div class="group-label" id="nav-${i}"><span class="idx" aria-hidden="true">0${i + 1} //</span> ${label}</div><ul aria-labelledby="nav-${i}">${items
		.map((m) => `<li><a href="${m.href}"${m.href === active ? ' class="active" aria-current="page"' : ''}>${icon(m.icon)}<span class="title">${esc(m.title)}</span></a></li>`).join('')}</ul></div>`).join('')}
	<div class="foot"><a href="${REPO}" rel="noopener">GitHub repó</a></div>
</nav>`;

const searchButton = (cls = '') => `<button type="button" class="search-open ${cls}" data-search>${icon('search')}<span>Keresés a jegyzetekben, kódban, PDF-ekben…</span><kbd>Ctrl K</kbd></button>`;

function page({ file, title, body, toc = [], nav = file }) {
	const tocHtml = toc.length > 2
		? `<details class="toc" open><summary>Tartalom</summary><ol>${toc.map((t) => `<li class="l${t.level}"><a href="#${esc(encodeURI(t.id))}">${esc(t.text)}</a></li>`).join('')}</ol></details>` : '';
	fs.writeFileSync(path.join(DIST, file), `<!doctype html>
<html lang="hu" data-theme="dark">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="dark light">
<meta name="robots" content="noindex">
<title>${esc(title)}${file === 'index.html' ? '' : ' · Adatb2'}</title>
<link rel="icon" href="assets/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="assets/style.css">
<script>try{const t=localStorage.getItem('adatb2-theme');if(t)document.documentElement.dataset.theme=t}catch{}</script>
<script src="assets/search-core.js" defer></script>
<script src="assets/app.js" defer></script>
</head>
<body>
<a class="skip-link" href="#main">Ugrás a tartalomra</a>
<div class="app">${navHtml(nav)}
<div class="scrim" data-nav="close" hidden></div>
<div class="main">
<header class="topbar">
<button id="nav-toggle" class="icon-btn menu" type="button" aria-label="Menü megnyitása" aria-controls="primary-nav" aria-expanded="false" data-nav="open">${icon('menu')}</button>
${searchButton('compact')}
<div class="spacer"></div>
<button id="theme" class="icon-btn" type="button" aria-label="Világos téma" aria-pressed="false">${icon('sun')}</button>
</header>
<div class="columns${tocHtml ? ' with-toc' : ''}">${tocHtml}
<main id="main" class="content" tabindex="-1">${body}</main>
</div></div></div>
<dialog id="search" aria-label="Keresés">
<div class="search-head">${icon('search', 20)}<input id="q" type="search" placeholder="pl. kurzor, ORA-01940, listagg…" autocomplete="off" spellcheck="false" role="combobox" aria-expanded="true" aria-controls="results" aria-label="Keresés"><button type="button" class="icon-btn" aria-label="Keresés bezárása" data-close>${icon('x')}</button></div>
<div class="filters" role="group" aria-label="Szűrés">${[['all', 'Minden'], ['note', 'Jegyzet'], ['code', 'SQL'], ['pdf', 'PDF']].map(([k, l], i) => `<button type="button" data-type="${k}" aria-pressed="${!i}">${l}</button>`).join('')}<span id="count" role="status"></span></div>
<ul id="results" role="listbox" aria-label="Találatok"></ul>
<div class="search-foot" aria-hidden="true"><span><kbd>↑</kbd> <kbd>↓</kbd> választás</span><span><kbd>Enter</kbd> megnyitás</span><span><kbd>Esc</kbd> bezárás</span></div>
</dialog>
</body>
</html>
`);
}
const header = (eyebrow, title, sub = '') => `<header class="page-head"><span class="eyebrow">// ${esc(eyebrow)}</span><h1>${esc(title)}</h1>${sub ? `<p>${sub}</p>` : ''}</header>`;

// ---------- build ----------
fs.rmSync(DIST, { recursive: true, force: true });
for (const d of ['assets/fonts', 'media', 'pdf']) fs.mkdirSync(path.join(DIST, d), { recursive: true });

const fonts = [
	['Inter Variable', '100 900', '@fontsource-variable/inter/files/inter-SUB-wght-normal.woff2'],
	...[500, 600, 700].map((w) => ['Chakra Petch', w, `@fontsource/chakra-petch/files/chakra-petch-SUB-${w}-normal.woff2`]),
	...[400, 500].map((w) => ['JetBrains Mono', w, `@fontsource/jetbrains-mono/files/jetbrains-mono-SUB-${w}-normal.woff2`])
];
const SUBSETS = {
	latin: 'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD',
	'latin-ext': 'U+0100-0130,U+0132-0151,U+0154-02BA,U+1E00-1E9F,U+1EF2-1EFF,U+20A0-20AB,U+20AD-20C0'
};
let css = '';
for (const [family, weight, src] of fonts)
	for (const [sub, range] of Object.entries(SUBSETS)) {
		const from = path.join(SITE, 'node_modules', src.replace('SUB', sub));
		fs.copyFileSync(from, path.join(DIST, 'assets/fonts', path.basename(from)));
		css += `@font-face{font-family:'${family}';font-weight:${weight};font-display:swap;src:url(fonts/${path.basename(from)}) format('woff2');unicode-range:${range}}\n`;
	}
for (const f of ['tokens.css', 'base.css', 'site.css']) css += fs.readFileSync(path.join(SITE, 'assets', f), 'utf8') + '\n';
fs.writeFileSync(path.join(DIST, 'assets/style.css'), css);
for (const f of ['app.js', 'search-core.js', 'favicon.svg']) fs.copyFileSync(path.join(SITE, 'assets', f), path.join(DIST, 'assets', f));

for (const note of NOTES) {
	const { title, html, toc } = renderNote(note);
	note.sections = toc.length;
	page({ file: `${note.out}.html`, title, toc, body: header('Jegyzet', title, `<a href="${BLOB}${encodeURI(note.file)}" rel="noopener">Forrás a GitHubon</a>`) + `<article class="prose">${html}</article>` });
}

const indexed = new Set();
let uniqueCode = 0;
for (const d of folderList) {
	const body = d.files.map((f) => {
		const { page: pg, id } = codeUrl.get(f);
		const src = decode(read(f)).replace(/\s+$/, '');
		const h = hash(f);
		if (!indexed.has(h)) {
			indexed.add(h);
			uniqueCode++;
			index.push({ t: 'code', p: d.title, h: path.basename(f), u: `${pg}#${id}`, l: `${id}-L`, x: src });
		}
		const lines = highlight(src).split('\n').map((l, i) => `<span class="line" id="${id}-L${i + 1}">${l}</span>`).join('\n');
		return `<section class="code frame file" id="${id}"><div class="code-bar"><h2>${esc(path.basename(f))}</h2><a href="${BLOB}${encodeURI(f)}" rel="noopener">GitHub</a><button type="button" class="copy">Másolás</button></div>${CODE_REMARKS[f] ? `<p class="remark">${icon('alert')} <span>${CODE_REMARKS[f]}</span></p>` : ''}<pre class="numbered" tabindex="0"><code>${lines}</code></pre></section>`;
	}).join('\n');
	page({
		file: `${d.out}.html`, title: d.title, nav: 'kod.html', body: header('SQL fájlok', d.title, `${d.files.length} fájl · <a href="kod.html">minden mappa</a>`) + `<div class="stack">${body}</div>`,
		toc: d.files.map((f, i) => ({ level: 2, text: path.basename(f), id: `f${i + 1}` }))
	});
}
const card = (href, title, text, ic) => `<a class="card frame" href="${href}">${icon(ic, 20)}<span><strong>${esc(title)}</strong><span>${esc(text)}</span></span></a>`;
const folderCards = (list) => `<div class="cards">${list.map((d) => card(`${d.out}.html`, d.title, d.files.map((f) => path.basename(f)).join(', '), 'terminal')).join('')}</div>`;
page({
	file: 'kod.html', title: 'SQL fájlok',
	body: header('Források', 'SQL fájlok', 'Gyakorlati anyagok és ZH szkriptek, mappánként.') +
		`<h2 class="sec">Gyakorlatok</h2>${folderCards(folderList.filter(isPractice))}<h2 class="sec">ZH-k</h2>${folderCards(folderList.filter((d) => !isPractice(d)))}`
});

let pdfPages = 0;
for (const p of pdfs) {
	const abs = path.join(ROOT, p.file);
	fs.copyFileSync(abs, path.join(DIST, p.url));
	const text = execFileSync('pdftotext', ['-enc', 'UTF-8', abs, '-'], { encoding: 'utf8', maxBuffer: 1 << 26 }).normalize('NFC');
	const pages = text.split('\f').map((t) => t.split('\n').map((l) => l.trim()).filter((l) => l && !/\S+@\S+\.\S+/.test(l)));
	if (!pages.at(-1).length) pages.pop();
	const lecture = path.basename(p.file).match(/^(\d\d)_oracle_adatbazis/);
	p.lecture = !!lecture;
	// Slide 1 is the course title; the lecture's topic is slide 2.
	const topic = (pages[1] ?? []).join(' ');
	const ZH = { zh1: 'ZH1', zh1_pot: 'ZH1 pót', zh2: 'ZH2', zh2_pot: 'ZH2 pót', zh3: 'ZH3', potzh: 'PótZH', ZH_szabalyok: 'ZH szabályok' };
	p.title = lecture ? `${Number(lecture[1])}. óra` : ZH[path.basename(p.file, '.pdf')] ?? (/zh(\d)_pr/.test(p.file.normalize('NFC')) ? `ZH${p.file.match(/zh(\d)_pr/)[1]} próba` : path.basename(p.file, '.pdf'));
	p.desc = `${lecture && topic ? `${topic} · ` : ''}${pages.length} oldal`;
	pages.forEach((lines, i) => {
		pdfPages++;
		if (lines.length) index.push({ t: 'pdf', p: `${p.title} (PDF)`, h: `${lines[0].slice(0, 90)} – ${i + 1}. oldal`, u: `${p.url}#page=${i + 1}`, x: lines.join('\n') });
	});
}
const pdfCards = (list) => `<div class="cards">${list.map((p) => card(p.url, p.title, p.desc, 'file')).join('')}</div>`;
page({
	file: 'pdf.html', title: 'PDF-ek',
	body: header('Források', 'PDF-ek', 'A keresés a PDF-ek szövegében is működik, és a megfelelő oldalra ugrik.') +
		`<h2 class="sec">Feladatsorok</h2>${pdfCards(pdfs.filter((p) => !p.lecture))}${pdfs.some((p) => p.lecture) ? `<h2 class="sec">Órai diák</h2>${pdfCards(pdfs.filter((p) => p.lecture))}` : ''}`
});

const quick = [
	['potzh.html#gyorskereso', 'Gyorskereső', 'Feladat szövege → melyik mintát használd', 'search'],
	['potzh.html#panik', 'Pánikgomb', 'ORA-hibaüzenet → megoldás', 'alert'],
	['potzh.html#d8', 'PótZH megoldás', 'INGATLANIRODA, mind a 8 feladat', 'check'],
	['potzh.html#taktika', 'Taktika', 'Hogyan ne fogyj ki az időből', 'clock']
];
const kpi = (v, l) => `<div class="kpi frame"><strong>${v}</strong><span>${l}</span></div>`;
page({
	file: 'index.html', title: 'Adatbázisok 2 jegyzetek',
	body: header('Oracle · SQL · PL/SQL', 'Adatbázisok 2 jegyzetek') + `
<div class="hero frame">${searchButton('big')}<p class="try"><span>Próbáld:</span> ${['asszociatív tömb', 'ORA-01940', 'listagg', 'szekvencia trigger', 'dinamikus sql'].map((q) => `<button type="button" data-search="${esc(q)}">${esc(q)}</button>`).join('')}</p></div>
<h2 class="sec">Gyorslinkek</h2><div class="cards quick">${quick.map((q) => card(...q)).join('')}</div>
<h2 class="sec">Jegyzetek</h2><div class="cards">${NOTES.map((n) => card(`${n.out}.html`, n.nav, n.desc, n.icon)).join('')}</div>
<h2 class="sec">Kereshető anyag</h2><div class="kpis">${kpi(NOTES.reduce((s, n) => s + n.sections, 0), 'jegyzetfejezet')}${kpi(uniqueCode, 'SQL fájl')}${kpi(pdfPages, 'PDF oldal')}</div>`
});
fs.writeFileSync(path.join(DIST, '404.html'), fs.readFileSync(path.join(DIST, 'index.html'), 'utf8').replace('<meta charset="utf-8">', '<meta charset="utf-8">\n<base href="/adatb2/">').replace(/<h1>.*?<\/h1>/, '<h1>Nincs ilyen oldal</h1>'));

for (const [from, to] of copied) fs.copyFileSync(path.join(ROOT, from), path.join(DIST, to));
fs.writeFileSync(path.join(DIST, 'assets/search-index.js'), `globalThis.SEARCH_DOCS=${JSON.stringify(index)};`);
fs.writeFileSync(path.join(DIST, '.nojekyll'), '');

// ---------- link check ----------
const pagesOut = fs.readdirSync(DIST).filter((f) => f.endsWith('.html') && f !== '404.html');
const ids = new Map(pagesOut.map((f) => [f, new Set([...fs.readFileSync(path.join(DIST, f), 'utf8').matchAll(/ id="([^"]+)"/g)].map((m) => m[1]))]));
const check = (from, href) => {
	const [p, frag] = href.replace(/&amp;/g, '&').split('#');
	const target = p || from;
	if (target.endsWith('.html')) {
		if (!ids.has(target)) warnings.push(`${from}: dead link ${href}`);
		else if (frag && !ids.get(target).has(decodeURIComponent(frag))) warnings.push(`${from}: dead anchor ${href}`);
	} else if (!fs.existsSync(path.join(DIST, target))) warnings.push(`${from}: dead link ${href}`);
};
for (const f of pagesOut)
	for (const m of fs.readFileSync(path.join(DIST, f), 'utf8').matchAll(/<(?:a|img)\b[^>]*? (?:href|src)="([^"]+)"/g)) if (!/^(https?:|mailto:)/.test(m[1])) check(f, m[1]);
for (const d of index) check('search index', d.u);

console.log(`${pagesOut.length} pages, ${index.length} search entries, index ${(fs.statSync(path.join(DIST, 'assets/search-index.js')).size / 1024).toFixed(0)} KB, ${pdfs.length} PDFs`);
for (const w of new Set(warnings)) console.warn('warning:', w);
if (process.argv.includes('--strict') && warnings.length) process.exit(1);
