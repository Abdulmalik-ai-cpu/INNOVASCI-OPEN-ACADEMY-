"""Builds 2-brand/brand-sheet.pdf and the blank letterheads. python3 build_brand_sheets.py"""
import json, pathlib, json
from engine import render_str, ROOT
from playwright.sync_api import sync_playwright
PACK = ROOT.parent
B = PACK/'2-brand'
def pdf(html, out, landscape=False, base=None):
    f = ROOT/'_tmp_sheet.html'; f.write_text(html, encoding='utf-8')
    with sync_playwright() as p:
        b = p.chromium.launch(); pg = b.new_page(); pg.goto('file://' + str(f)); pg.wait_for_timeout(300)
        pg.pdf(path=str(out), print_background=True, prefer_css_page_size=True); b.close()
    f.unlink()
# --- blank letterheads (same header/footer partials as every letter)
for prof, name in ((None, 'letterhead-blank.pdf'), (str(ROOT/'data'/'sample_profile_filled.json'), 'letterhead-blank-with-sample-profile.pdf')):
    profile = json.loads(pathlib.Path(prof or ROOT/'data'/'institution_profile.json').read_text(encoding='utf-8'))
    tpl = '<!doctype html><html><head><meta charset="utf-8"><base href="%s/">{{>css}}</head><body><div class="page">{{>header}}<div class="body"></div>{{>footer}}</div></body></html>' % ROOT.as_uri()
    pdf(render_str(tpl, {'institution': profile, 'doctype': {'watermark_on': False}}), B/'letterhead'/name)
# --- brand sheet
L = '../2-brand/logos/'; S = '../2-brand/stamps/'
man = json.load(open(ROOT.parent.parent/'stamp_manifest.json')) if (ROOT.parent.parent/'stamp_manifest.json').exists() else None
def stamps(folder, items, w):
    return ''.join('<figure style="width:%s"><img src="%s%s/stamp-%s.png"><figcaption>%s</figcaption></figure>' % (w, S, folder, s, c) for s, c in items)
off = [('academic-director','Academic Director'),('registrar','Registrar'),('admissions-office','Admissions Office'),('examinations-office','Examinations Office'),('finance-office','Finance Office'),('student-support','Student Support'),('career-services','Career Services'),('alumni-communications','Alumni and Communications'),('curriculum-quality','Curriculum and Quality'),('data-protection','Data Protection Office'),('programme-lead','Programme Lead')]
fac = [('programme-lead-cls','Computational Life Sciences'),('programme-lead-cms','Computational Molecular Sciences'),('programme-lead-das','Digital Agriculture')]
fn = [('official','Official'),('certified-true-copy','Certified true copy'),('issued','Issued'),('verified','Verified'),('paid','Paid'),('received','Received'),('approved','Approved'),('provisional','Provisional'),('superseded','Superseded'),('revoked','Revoked'),('void','Void'),('specimen','Specimen'),('confidential','Confidential'),('exempt','Exempt'),('draft','Draft')]
sw = [('#102A72','Navy','text, rules, stamps'),('#035DF7','Deep Blue','app icon, links'),('#067FF2','Blue',''),('#3A31F8','Electric Blue',''),('#780AFA','Purple','taglines, accents'),('#03C9CA','Cyan','gradient end')]
html = '''<!doctype html><html><head><meta charset="utf-8"><base href="%s/"><style>
@page{size:A4;margin:0}*{box-sizing:border-box;margin:0;padding:0}html,body{font-family:'Inter',sans-serif;color:#102A72;-webkit-print-color-adjust:exact;print-color-adjust:exact}
.p{width:210mm;height:297mm;padding:12mm 16mm;page-break-after:always;position:relative}.p:last-child{page-break-after:auto}
h1{font-family:'Inter Display','Inter';font-size:21pt;letter-spacing:-.4pt}h2{font-size:8pt;letter-spacing:1.4pt;text-transform:uppercase;color:#780AFA;margin:4.6mm 0 2mm}
.k{font-size:8pt;color:#5B6A94;margin-top:1mm}.row{display:flex;gap:4mm;flex-wrap:wrap;align-items:center}
.tile{border:.3mm solid #D9DFEE;border-radius:2mm;padding:4mm;display:flex;align-items:center;justify-content:center}.tile img{display:block}
.dk{background:#102A72;border-color:#102A72}.bl{background:#035DF7;border-color:#035DF7}
figure{text-align:center}figure img{width:100%%;display:block}figcaption{font-size:6.4pt;margin-top:.6mm;color:#5B6A94;line-height:1.2}
.sw{width:25mm}.row{gap:3mm}.sw i{display:block;height:13mm;border-radius:2mm}.sw b{display:block;font-size:7.4pt;margin-top:1mm}.sw span{font-size:6.6pt;color:#5B6A94}
ul{font-size:8.2pt;line-height:1.55;padding-left:4mm;columns:2;column-gap:8mm}li{margin-bottom:1mm;break-inside:avoid}
</style></head><body>
<div class="p"><h1>InnovaSci Open Academy: brand sheet</h1><div class="k">Academy seal (the Academy logo) and the INNOVASCI LIMITED emblem (the parent company). Files are in 2-brand/logos, small-mark and stamps.</div>
<h2>Primary lockup</h2><div class="tile"><img src="%sacademy-lockup-horizontal-colour.png" style="width:140mm"></div>
<h2>Academy seal</h2><div class="row">
<div class="tile" style="width:40mm;padding:2mm"><img src="%sacademy-seal-colour-600px.png" style="width:32mm"></div><div class="tile" style="width:41mm"><img src="%sacademy-seal-navy-600px.png" style="width:33mm"></div><div class="tile dk" style="width:41mm"><img src="%sacademy-seal-white-500px.png" style="width:33mm"></div><div class="tile" style="width:41mm"><img src="%sacademy-seal-watermark-strong.png" style="width:33mm"></div></div>
<div class="k">Colour (default) · Navy (one colour) · White (on dark or Deep Blue) · Watermark (documents, three strengths)</div>
<h2>Parent company and small mark</h2><div class="row"><div class="tile" style="width:41mm"><img src="%sinnovasci-emblem-colour-400px.png" style="width:30mm"></div><div class="tile dk" style="width:41mm"><img src="%sinnovasci-emblem-white.png" style="width:30mm"></div><div class="tile" style="width:41mm"><img src="%s../small-mark/small-mark-colour.png" style="width:30mm"></div><div class="tile" style="width:41mm"><img src="%s../small-mark/icon-blue-192.png" style="width:30mm"></div></div>
<div class="k">INNOVASCI LIMITED emblem (colour, white) · small mark (flask and brain of the seal) · app icon</div>
<div class="tile" style="margin-top:3mm;padding:2mm"><img src="%sacademy-powered-by-innovasci-colour.png" style="width:90mm"></div>
<h2>Colour</h2><div class="row">%s</div>
<h2>Rules</h2><ul><li>The seal is the Academy's logo. The emblem is the parent company's and appears only in "Powered by InnovaSci" and, if wanted, as a watermark.</li><li>Use the white seal on Navy or Deep Blue. Use the navy seal when only one colour is printed.</li><li>Keep clear space around the seal equal to the height of the ring lettering. Minimum size: 14 mm on paper, 48 px on screen.</li><li>Never recolour, stretch, rotate, outline or add effects to the seal.</li><li>Typeface: Inter and Inter Display. The certificate adds Lora (open licence) for names and programme titles.</li><li>The legal name is INNOVASCI OPEN ACADEMY. The trading name InnovaSci Open Academy is used in headers and wordmarks. The Academy is a non-degree academy: no document calls a certificate a degree.</li></ul></div>
<div class="p"><h1>Stamps</h1><div class="k">Digital stamps are graphics. The signature itself is a cryptographic certificate applied to the PDF, never a scanned image.</div>
<h2>Officers and offices</h2><div class="row">%s</div><h2>Programme Leads by Domain</h2><div class="row">%s</div><h2>Functional stamps</h2><div class="row">%s</div></div>
</body></html>''' % (ROOT.as_uri(), L, L, L, L, L, L, L, L, L, L, ''.join('<div class="sw"><i style="background:%s"></i><b>%s</b><span>%s<br>%s</span></div>' % (c, n, c, u) for c, n, u in sw), stamps('officers', off, '31mm'), stamps('domain-leads', fac, '31mm'), stamps('functional', fn, '31mm'))
pdf(html, B/'brand-sheet.pdf')
print('brand sheet and letterheads done')
