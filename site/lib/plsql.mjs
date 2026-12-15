// Minimal PL/SQL highlighter. Returns HTML; every token is closed at line ends,
// so callers can split the result on "\n" and wrap lines safely.
export const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

const KW = new Set(`accessible add after all alter and any as asc associative at authid autonomous_transaction audit before begin between body bulk by
cascade case check close cluster collect column comment commit compile connect constant constraint constraints constructor continue create current current_schema cursor
database declare default definer deferrable delete desc disable distinct drop each else elsif enable end escape exception exception_init exclusive exec execute exists exit
external fetch final first following for forall force foreign from full function generated global goto grant group having identified identity if immediate in increment index
indices initially inner insert instantiable instead intersect into is join key kill last left level like limit lock loop map materialized matched member merge minus minvalue maxvalue
mode modify multiset natural new next nocache nocopy nocycle not nowait null of off offset old on only open option or order others out outer over package partition pipe
pipelined pivot pls_integer pragma preceding primary prior privileges procedure public quota raise range record ref references refresh rename replace result return returning reverse
revoke right rollback row rows rowtype save savepoint select self sequence serveroutput session set share start statement static store subtype synonym system table tablespace
temporary then to trigger truncate type unbounded under union unique unlimited update use user using values view wait when whenever where while with without work xmltype
binary_integer blob boolean char clob date float integer interval long nclob number nvarchar2 raw rowid timestamp varchar varchar2 true false`.split(/\s+/));
const FN = new Set(`abs add_months avg cast ceil chr coalesce concat count decode dense_rank extract floor greatest initcap instr lag last_day lead least length listagg lower lpad ltrim
max min mod months_between next_day nvl nvl2 power rank regexp_like regexp_replace regexp_substr replace round row_number rpad rtrim sign sqlcode sqlerrm sqrt substr sum sys_context
sysdate systimestamp to_char to_date to_number to_timestamp translate trim trunc upper raise_application_error deleting inserting updating nextval currval`.split(/\s+/));

const RE = new RegExp([
	/(?<com>--[^\n]*|\/\*[\s\S]*?(?:\*\/|$))/,
	/(?<str>[nN]?[qQ]'(?:\[[\s\S]*?\]|\{[\s\S]*?\}|\([\s\S]*?\)|<[\s\S]*?>|([^\s\w])[\s\S]*?\2)'|'(?:[^']|'')*'?)/,
	/(?<qid>"[^"\n]*")/,
	/(?<num>\b\d+(?:\.\d+)?\b)/,
	/(?<word>[\p{L}_][\p{L}\p{N}_$#]*)/
].map((r) => r.source).join('|').replace('\\2', '\\k<qd>').replace('([^\\s\\w])', '(?<qd>[^\\s\\w])'), 'gu');

const wrap = (cls, s) => s.split('\n').map((l) => (l ? `<span class="${cls}">${esc(l)}</span>` : '')).join('\n');

export function highlight(src) {
	let out = '';
	let at = 0;
	for (const m of src.matchAll(RE)) {
		out += esc(src.slice(at, m.index));
		at = m.index + m[0].length;
		const g = m.groups;
		if (g.com) out += wrap('t-com', m[0]);
		else if (g.str) out += wrap('t-str', m[0]);
		else if (g.num) out += wrap('t-num', m[0]);
		else if (g.word) {
			const w = g.word.toLowerCase();
			const call = /^\s*\(/.test(src.slice(at, at + 4));
			if (FN.has(w) && (call || !KW.has(w))) out += wrap('t-fn', m[0]);
			else if (KW.has(w)) out += wrap('t-kw', m[0]);
			else if (/^(dbms|utl|user|all|dba|v\$|sys)_?\w*/.test(w) && /^(dbms_|utl_|user_|all_|dba_|v\$)/.test(w)) out += wrap('t-fn', m[0]);
			else out += esc(m[0]);
		} else out += esc(m[0]);
	}
	return out + esc(src.slice(at));
}
