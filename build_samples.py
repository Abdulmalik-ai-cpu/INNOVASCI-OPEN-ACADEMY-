"""Render sample PDFs for every document type. Needs Python 3, Playwright (Chromium) and the Inter font.
   python3 build_samples.py            all documents
   python3 build_samples.py invoice    one document"""
import json, pathlib, sys
from engine import render
from playwright.sync_api import sync_playwright
R = pathlib.Path(__file__).parent
data = json.load(open(R/'data'/'sample_data.json', encoding='utf-8'))
types = [k for k in json.load(open(R/'data'/'document_types.json', encoding='utf-8')) if not k.startswith('_')]
want = sys.argv[1:] or types
filled = str(R/'data'/'sample_profile_filled.json')
with sync_playwright() as p:
    b = p.chromium.launch()
    for d in want:
        c = dict(data); c['doc'] = data['docs'][d]
        base = 'https://verify.example.org/'
        c['verify'] = {'url': base + c['doc']['ref'], 'code': c['doc']['ref']}
        jobs = [(None, d + '.pdf')]
        if d in ('invoice', 'admission_letter'): jobs.append((filled, d + '-with-sample-RC-and-address.pdf' if d == 'invoice' else d + '-with-sample-profile.pdf'))
        for prof, name in jobs:
            h, _ = render(d, c, prof)
            f = R/f'_tmp_{d}.html'; f.write_text(h, encoding='utf-8')
            pg = b.new_page(); pg.goto('file://' + str(f)); pg.wait_for_timeout(250)
            over = pg.evaluate("Array.from(document.querySelectorAll('.body,.rbody')).map(e=>Math.round((e.scrollHeight-e.clientHeight)/3.7795)).filter(v=>v>0)")
            if over: print('WARNING overflow (mm):', name, over)
            pg.pdf(path=str(R/'samples'/name), print_background=True, prefer_css_page_size=True)
            pg.close(); f.unlink()
        print('ok', d)
    b.close()
