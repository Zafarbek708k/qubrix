"""Build the static Qubrix project pages with Python 3 (no external packages)."""
from html import escape
from pathlib import Path
from shutil import copyfile
from content import copy, faq, languages
from policy import sections, sources

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'docs'
BASE = 'https://zafarbek708k.github.io/qubrix/'
EMAIL = 'mrkarimov708k@gmail.com'
POLICY = 'privacy-policy.html'
ICONS = {
    'up': 'M12 20V4m-7 7 7-7 7 7',
    'next': 'M4 12h16m-7-7 7 7-7 7',
    'external': 'M5 19 19 5M6 5h13v13',
    'down': 'M12 4v16m-7-7 7 7 7-7',
    'download': 'M12 3v12m-5-5 5 5 5-5M4 15v4q0 2 2 2h12q2 0 2-2v-4',
    'lock': 'M7 10V7a5 5 0 0 1 10 0v3M6 10h12a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2M12 14v3',
    'menu': 'M3 7h18M3 17h18',
    'close': 'M5 5l14 14M5 19 19 5',
    'mail': 'M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2M2 6l10 8L22 6',
    'check': 'M4 12l5 5L20 6',
    'link': 'M10 13a5 5 0 0 0 7.5.5l3-3a5 5 0 0 0-7-7L12 5m2 6a5 5 0 0 0-7.5-.5l-3 3a5 5 0 0 0 7 7L12 19',
    'plus': 'M4 12h16M12 4v16',
    'scan': 'M3 9V6q0-3 3-3h3m6 0h3q3 0 3 3v3m0 6v3q0 3-3 3h-3m-6 0H6q-3 0-3-3v-3M2 12h20',
    'palette': 'M12 2a10 10 0 0 0 0 20c2 0 2.5-1.4 1.6-3-1.3-2.2.2-3.5 2.4-3.5h1c7.6 0 6.7-13.5-5-13.5ZM7 10v.2M11 6.8V7m5 2v.2M7 15v.2',
    'send': 'm3 10 18-7-7 18-3-8-8-3Zm8 3L21 3',
}

def icon(name, size=20):
    return f'<svg aria-hidden="true" viewBox="0 0 24 24" width="{size}" height="{size}" fill="none" stroke="currentColor" stroke-linejoin="round" stroke-linecap="round" stroke-width="1.8"><path d="{ICONS[name]}"/></svg>'

def directory(lang):
    return '' if lang == 'uz' else lang + '/'

def shell(i, policy=False):
    lang = languages[i]
    t = {k: v[i] for k, v in copy.items()}
    prefix = '../' if i else './'
    assets = prefix + 'assets/'
    leaf = POLICY if policy else ''
    url = BASE + directory(lang) + leaf
    title = t['policyTitle' if policy else 'title']
    desc = escape(t['policyIntro' if policy else 'lead'])
    alt = ''.join(f'<link rel="alternate" hreflang="{l}" href="{BASE}{directory(l)}{leaf}">\n' for l in languages)
    langbar = ''.join(f'<a href="{prefix}{directory(l)}{leaf}" lang="{l}" hreflang="{l}"'+
                      (' aria-current="page"' if l == lang else '')+f'>{l.upper()}</a>' for l in languages)
    logo = f'<a class="brand" href="./"><img width="40" height="40" alt="" src="{assets}app-icon.svg">Qubrix</a>'
    mail = f'<a href="mailto:{EMAIL}">{EMAIL}</a>'
    links = f'<a href="./#features">{t["learn"]}</a><a href="./#studio">{t["demo"]}</a><a href="./#faq">{t["questions"]}</a>'
    links += f'<a href="{POLICY}"'+(' aria-current="page"' if policy else '')+f'>{t["privacy"]}</a>'
    scripts = '' if policy else f'<script src="{assets}encoder.js" defer></script>'
    head = f"""<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title>
<meta name="theme-color" content="#0b0b13">
<meta name="description" content="{desc}">
<meta name="referrer" content="strict-origin-when-cross-origin">
<link rel="canonical" href="{url}">
{alt}<link rel="alternate" hreflang="x-default" href="{BASE}{leaf}">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:type" content="website">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{BASE}assets/icon.png">
<meta name="twitter:card" content="summary">
<link rel="icon" href="{assets}app-icon.svg" type="image/svg+xml">
<link rel="preload" href="{assets}manrope-variable.ttf" as="font" type="font/ttf" crossorigin>
<link rel="stylesheet" href="{assets}site.css">
{scripts}<script src="{assets}site.js" defer></script>
</head>
<body id="top" class="{'policy' if policy else 'landing'}">
<a class="skip" href="#main">{t['skip']}</a>
<header><div class="shell navline">
{logo}
<nav id="navigation" aria-label="{t['nav']}">{links}</nav>
<div class="right"><div class="languages" role="group" aria-label="{t['lang']}">{langbar}</div>
<a class="contact" href="mailto:{EMAIL}">{t['contact']} {icon('external',15)}</a>
<button class="menu" hidden aria-expanded="false" aria-controls="navigation" aria-label="{t['nav']}">{icon('menu')}{icon('close')}</button></div>
</div></header>"""
    footer = f"""<footer><div class="shell">
<div class="foot">{logo}<nav aria-label="{t['nav']}">{links}</nav><a class="top" href="#top">{t['top']} {icon('up',16)}</a></div>
<div class="end"><span>© 2026 <a href="https://zafarbek708k.github.io/">Zafarbek Karimov</a></span>{mail}</div>
</div></footer>
</body></html>
"""
    if policy:
        toc, body = '', ''
        for n, (key, names, paragraphs) in enumerate(sections, 1):
            toc += f'<a href="#{key}">{n}. {names[i]}</a>\n'
            text = ''.join(f'<p>{escape(p)}</p>' for p in paragraphs[i].splitlines())
            refs = ''.join(f'<a href="{u}">{label[i]} {icon("external",13)}</a>' for u,label in sources.get(key, []))
            if key == 'contact':
                refs = mail
            body += f'<section id="{key}"><h2>{n}. {names[i]}</h2>{text}' + (f'<div class="refs">{refs}</div>' if refs else '') + '</section>\n'
        return head + f"""
<main class="shell" id="main">
<div class="policy-head">
<a class="back" href="./">{icon('next',17)} {t['back']}</a>
<h1>{t['policyTitle']}</h1>
<p>{t['policyIntro']}</p>
<div class="meta"><span>{t['effective']} · <time datetime="2026-12-31">{t['date']}</time></span>
<span>{t['developer']} · Zafarbek Karimov</span>{mail}</div>
</div>
<div class="reading"><aside><strong>{t['contents']}</strong>{toc}</aside><article>{body}</article></div>
</main>
""" + footer
    features = ''.join(f'<article><div class="symbol">{icon(picture,27)}</div><h3>{t[key+"Title"]}</h3><p>{t[key+"Text"]}</p></article>\n'
        for key,picture in [('scan','scan'),('design','palette'),('export','send')])
    answers = ''.join(f'<details><summary>{title[i]}{icon("plus")}</summary><p>{answer[i]}</p></details>\n' for title,answer in faq)
    styles = ''.join(f'<button type="button" data-style="{idx}" aria-pressed="{str(idx==0).lower()}"><canvas width="128" height="128" aria-hidden="true"></canvas>{name}</button>\n'
                     for idx,name in enumerate(t['names']))
    return head + f"""
<main id="main">
<section class="hero shell">
<div class="intro">
<p class="platform"><span></span>{t['platforms']}</p>
<h1>{t['hero']}<br><em>{t['accent']}</em></h1>
<p class="lead">{t['lead']}</p>
<div class="actions"><a class="button" href="#studio">{t['try']} {icon('next')}</a>
<a class="secondary" href="#features">{t['learn']} {icon('down',17)}</a></div>
</div>
<div class="showcase">
<div aria-hidden="true" class="orbits"><i></i><i></i><i></i><b></b><b></b></div>
<div class="phone"><img src="{assets}iphone.png" width="1206" height="2622" fetchpriority="high" alt="{t['alt']}"></div>
<div aria-hidden="true" class="float-qr" hidden><canvas id="sticker" width="420" height="420"></canvas></div>
<div aria-hidden="true" class="colors"><i></i><i></i><i></i><i></i></div>
</div>
</section>
<section id="features" class="section shell">
<div class="eyebrow">{t['app']}</div>
<h2>{t['featuresTitle']} <em>{t['featuresAccent']}</em></h2>
<div class="features">{features}</div>
</section>
<section class="section shell" id="studio">
<div class="editor">
<div class="controls">
<div class="eyebrow">{t['studio']}</div><h2>{t['demoTitle']}</h2>
<p>{t['demoText']}</p>
<noscript>{t['nojs']}</noscript>
<div id="form" hidden>
<label for="value">{t['value']}</label>
<div class="input">{icon('link')}<input type="text" id="value" spellcheck="false" autocapitalize="off" autocomplete="off" aria-describedby="error" value="{BASE}" dir="auto"></div>
<p id="error" role="status" data-empty="{t['empty']}" data-long="{t['long']}"></p>
<fieldset><legend>{t['styles']}</legend><div class="styles">{styles}</div></fieldset>
<div class="local">{icon('lock',15)} {t['local']}</div>
</div></div>
<div class="result" hidden>
<div class="qr"><canvas id="preview" role="img" aria-label="{t['png']}"></canvas></div>
<button class="button" id="save">{icon('download')}{t['save']}</button>
</div></div></section>
<section class="section shell faq" id="faq">
<div><div class="eyebrow">{t['support']}</div><h2>{t['faqTitle']}</h2></div>
<div>{answers}</div></section>
<section class="support shell"><h2>{t['help']}</h2><a href="mailto:{EMAIL}">{icon('mail')}{EMAIL}</a></section>
</main>
""" + footer

if __name__ == '__main__':
    (OUT / 'assets').mkdir(exist_ok=True)
    for asset in ['app-icon.svg', 'app-icon-500.png']:
        copyfile(ROOT / 'assets' / asset, OUT / 'assets' / ('icon.png' if asset.endswith('png') else asset))
    for i, lang in enumerate(languages):
        path = OUT / directory(lang)
        path.mkdir(exist_ok=True)
        for page in ('index.html', POLICY):
            (path / page).write_text(shell(i, page == POLICY), encoding='utf8')
    paths = [directory(lang) + leaf for lang in languages for leaf in ('', POLICY)]
    sitemap = ''.join(f'  <url><loc>{BASE}{p}</loc></url>\n' for p in paths)
    (OUT / 'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'+sitemap+'</urlset>\n')
