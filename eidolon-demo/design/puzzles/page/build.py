import os, re, json, html
from PIL import Image
A = '/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents'
OUT = A + '/page/site'
SRC = {'bronze':'physics','lamp':'design','quarry':'structure','veil':'myth','sunwise':'design',
       'veils':'styles','wake':'styles','ages':'structure','chisel':'physics','graeae':'myth'}

BACK = ('<a class="ideas-back" href="./" onclick="if(history.length>1){history.back();return false;}" '
        'style="display:inline-block;margin:0 0 6px;color:#b9a9b9;font:500 13px Inter,system-ui,sans-serif;'
        'text-decoration:none;border:1px solid #4b3d52;border-radius:999px;padding:5px 12px;">← Οι δέκα γρίφοι</a>')

for k, d in SRC.items():
    s = open(f'{A}/{d}/play_{k}.html', encoding='utf-8').read()
    if not s.lstrip().lower().startswith('<!doctype'):
        s = ('<!doctype html>\n<html lang="el">\n<head>\n<meta charset="utf-8">\n'
             '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n' + s)
    # back link: right after <body ...> if present, else before the first <main or .wrap
    m = re.search(r'<body[^>]*>', s)
    if m:
        s = s[:m.end()] + '\n' + BACK + '\n' + s[m.end():]
    else:
        m = re.search(r'<(main|div class="wrap")[^>]*>', s)
        s = s[:m.end()] + '\n' + BACK + '\n' + s[m.end():]
    open(f'{OUT}/play_{k}.html', 'w', encoding='utf-8').write(s)
    im = Image.open(f'{A}/page/paint/paint_{k}.png').convert('RGB')
    w = 1200; im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    im.save(f'{OUT}/img/{k}.jpg', quality=80, optimize=True, progressive=True)

cards = json.load(open(A + '/page/cards.json', encoding='utf-8'))
others = json.load(open(A + '/page/others.json', encoding='utf-8'))
E = html.escape
def card(i, c):
    nums = ''.join(f'<li>{E(n)}</li>' for n in c['nums'])
    rows = ''.join(f'<div class="kv"><dt>{E(t)}</dt><dd>{E(v)}</dd></div>' for t, v in c['rows'])
    pick = '<span class="pick">Πρόταση</span>' if c.get('pick') else ''
    return f'''
<article class="card" id="{c['id']}">
  <a class="pic" href="play_{c['id']}.html" aria-label="Παίξε: {E(c['name'])}"><img src="img/{c['id']}.jpg" alt="{E(c['alt'])}" loading="{'eager' if i < 2 else 'lazy'}" width="1200" height="{c['h']}"></a>
  <div class="body">
    <div class="top"><span class="num">{i+1}</span><span class="src">{E(c['src'])}</span>{pick}</div>
    <h2>{E(c['name'])}</h2>
    <p class="hook">{E(c['hook'])}</p>
    <dl>{rows}</dl>
    <ul class="nums">{nums}</ul>
    <a class="play" href="play_{c['id']}.html">Παίξε →</a>
  </div>
</article>'''
for c in cards:
    c['h'] = Image.open(f"{OUT}/img/{c['id']}.jpg").height
body = ''.join(card(i, c) for i, c in enumerate(cards))
oth = ''
for g in others:
    items = ''.join(f'<li><b>{E(n)}</b> {E(t)}</li>' for n, t in g['items'])
    oth += f'<section class="grp"><h3>{E(g["name"])}</h3><ul>{items}</ul></section>'
tpl = open(A + '/page/index_tpl.html', encoding='utf-8').read()
open(OUT + '/index.html', 'w', encoding='utf-8').write(tpl.replace('<!--CARDS-->', body).replace('<!--OTHERS-->', oth))
print('ok', len(cards), 'cards', sum(len(g['items']) for g in others), 'others')
