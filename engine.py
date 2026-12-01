"""INNOVASCI OPEN ACADEMY: document merge engine (reference implementation).
Same engine as the InnovaSci Open University pack. Rules (Sub-Master Prompt G, Documents Engine):
  * nothing about the institution is hardcoded: every institution detail comes from
    data/institution_profile.json; an empty optional field is omitted (no blank label);
  * a field a document type REQUIRES (data/required_fields.json) blocks rendering with a message naming it;
  * per-document-type configuration (seal, signature, watermark strength, QR, orientation)
    is DATA in data/document_types.json, exactly as Sub-Master G specifies;
  * a new document type = a new template file + a new row in document_types.json, no new rendering code.
Syntax: {{a.b}} (escaped)  {{{a.b}}} (raw HTML)  {{#if a}}..{{else}}..{{/if}}
        {{#each list}}..{{/each}} or {{#each list as x}}..{{/each}} (nestable; default name 'item', plus 'index')
        {{>partial}}
"""
import json, re, html, sys, pathlib
ROOT = pathlib.Path(__file__).parent

def get(ctx, path):
    cur = ctx
    for p in path.strip().split('.'):
        if isinstance(cur, dict) and p in cur: cur = cur[p]
        elif isinstance(cur, (list, tuple)) and p.isdigit() and int(p) < len(cur): cur = cur[int(p)]
        else: return None
    return cur

def truthy(v):
    return v not in (None, "", [], {}, False)

_EACH = re.compile(r'\{\{#each ([\w.]+)(?: as (\w+))?\}\}|\{\{/each\}\}')

def _each_blocks(tpl, ctx):
    out, pos = [], 0
    while True:
        m = _EACH.search(tpl, pos)
        if not m: out.append(tpl[pos:]); break
        if m.group(0) == '{{/each}}':   # stray close: keep literally
            out.append(tpl[pos:m.end()]); pos = m.end(); continue
        out.append(tpl[pos:m.start()])
        depth, scan = 1, m.end()
        while depth:
            n = _EACH.search(tpl, scan)
            if not n: raise ValueError('unclosed {{#each %s}}' % m.group(1))
            depth += 1 if n.group(0) != '{{/each}}' else -1
            scan = n.end()
        inner = tpl[m.end():n.start()]
        lst = get(ctx, m.group(1)) or []
        name = m.group(2) or 'item'
        for i, it in enumerate(lst):
            c = dict(ctx); c[name] = it; c['index'] = i + 1; c['first'] = (i == 0); c['last'] = (i == len(lst) - 1)
            out.append(render_str(inner, c))
        pos = n.end()
    return ''.join(out)

def render_str(tpl, ctx):
    for _ in range(3):
        tpl = re.sub(r'\{\{>\s*(\w+)\s*\}\}', lambda m: (ROOT/'partials'/f'{m.group(1)}.html').read_text(encoding='utf-8'), tpl)
    tpl = _each_blocks(tpl, ctx)
    pat = re.compile(r'\{\{#if ([\w.]+)\}\}((?:(?!\{\{#if ).)*?)\{\{/if\}\}', re.S)
    while True:
        new = pat.sub(lambda m: (lambda a, b: a if truthy(get(ctx, m.group(1))) else b)(*((m.group(2).split('{{else}}', 1) + [''])[:2])), tpl)
        if new == tpl: break
        tpl = new
    def raw(m):
        v = get(ctx, m.group(1)); return '' if v is None else str(v)
    tpl = re.sub(r'\{\{\{\s*([\w.]+)\s*\}\}\}', raw, tpl)
    def var(m):
        v = get(ctx, m.group(1))
        if isinstance(v, list): v = ', '.join(map(str, v))
        return '' if v is None else html.escape(str(v))
    return re.sub(r'\{\{\s*([\w.]+)\s*\}\}', var, tpl)

def check_required(doc_type, ctx):
    req = json.loads((ROOT/'data'/'required_fields.json').read_text(encoding='utf-8'))
    missing = [f for f in req.get(doc_type, []) if not truthy(get(ctx, f))]
    if missing:
        raise ValueError(f"Cannot issue '{doc_type}': required field(s) not set: {', '.join(missing)}")

def qr_svg(text, colour='#102A72'):
    """Real QR code (reportlab encoder), returned as inline SVG."""
    from reportlab.graphics.barcode import qrencoder
    q = qrencoder.QRCode(None, qrencoder.QRErrorCorrectLevel.M); q.addData(text); q.make()
    n = q.getModuleCount(); b = 2
    cells = ''.join('M%d,%dh1v1h-1z' % (c + b, r + b) for r in range(n) for c in range(n) if q.isDark(r, c))
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" shape-rendering="crispEdges"><rect width="100%%" height="100%%" fill="#fff"/>'
            '<path fill="%s" d="%s"/></svg>') % (n + 2*b, n + 2*b, colour, cells)

# ---- pagination (explicit pages so every page carries header, footer and "Page x of y")
def paginate_transcript(ctx, capacity=230.0):
    levels = (get(ctx, 'transcript.levels') or [])
    blocks = []
    for lv in levels:
        h = 8.6 + (7.0 if lv.get('exempt') else 5.5 * (len(lv.get('courses', [])) + 3))   # heading + header row + courses + project + summary
        blocks.append({'level': lv, 'h': h})
    pages, cur, used = [], [], 47.0      # first page also carries the student panel
    for b in blocks:
        if used + b['h'] > capacity and cur:
            pages.append(cur); cur, used = [], 0.0
        cur.append(b); used += b['h']
    if cur: pages.append(cur)
    # reserve the last page for summary, bands, rules, signatures and verification (about 150 mm)
    if pages and sum(b['h'] for b in pages[-1]) + (47.0 if len(pages) == 1 else 0) > capacity - 150:
        pages.append([])
    total = len(pages)
    return [{'number': i + 1, 'total': total, 'blocks': p, 'is_first': i == 0, 'is_last': i == total - 1} for i, p in enumerate(pages)]

PAGINATORS = {'transcript': paginate_transcript}

def render(doc_type, data, profile_path=None):
    profile = json.loads(pathlib.Path(profile_path or ROOT/'data'/'institution_profile.json').read_text(encoding='utf-8'))
    types = json.loads((ROOT/'data'/'document_types.json').read_text(encoding='utf-8'))
    ctx = dict(data); ctx['institution'] = profile
    dt = dict(types.get(doc_type, {})); ctx['doctype'] = dt
    dt['watermark_on'] = dt.get('watermark', 'none') != 'none'
    check_required(doc_type, ctx)
    v = ctx.get('verify') or {}
    if v.get('url'):
        v = dict(v); v['qr'] = qr_svg(v['url']); ctx['verify'] = v
    if doc_type in PAGINATORS: ctx['pages'] = PAGINATORS[doc_type](ctx)
    tpl = (ROOT/'templates'/f'{doc_type}.html').read_text(encoding='utf-8')
    out = render_str(tpl, ctx)
    # assets resolve against the package root whatever folder the HTML is written to
    out = out.replace('<head>', '<head><base href="%s/">' % ROOT.as_uri(), 1)
    return out, {'profile_snapshot': profile, 'profile_version': profile.get('_meta', {}).get('version'), 'document_type': doc_type, 'document_type_config': types.get(doc_type)}

if __name__ == '__main__':
    doc_type, data_file, out_file = sys.argv[1:4]
    prof = sys.argv[4] if len(sys.argv) > 4 else None
    h, snap = render(doc_type, json.loads(pathlib.Path(data_file).read_text(encoding='utf-8')), prof)
    pathlib.Path(out_file).write_text(h, encoding='utf-8')
    pathlib.Path(out_file + '.snapshot.json').write_text(json.dumps(snap, indent=2, ensure_ascii=False), encoding='utf-8')
