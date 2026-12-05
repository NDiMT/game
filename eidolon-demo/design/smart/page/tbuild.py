# the four families on one page, each playable: cards.json -> out/index.html + game_<id>.html + img/<id>.jpg
import re, json, html, os, sys
from PIL import Image
S = '/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/smart'
OUT = S + '/page/out_t'; os.makedirs(OUT + '/img', exist_ok=True)
BACK = ('<a class="ideas-back" href="./" onclick="if(history.length>1){history.back();return false;}" '
        'style="display:inline-block;margin:0 0 6px;color:#b9a9b9;font:500 13px Inter,system-ui,sans-serif;'
        'text-decoration:none;border:1px solid #4b3d52;border-radius:999px;padding:5px 12px;">← Οι πύργοι</a>')
cards = json.load(open(S + '/page/cards_t.json', encoding='utf-8'))
E = html.escape
for c in cards:
    s = open(c['src'], encoding='utf-8').read()
    if not s.lstrip().lower().startswith('<!doctype'):
        s = ('<!doctype html>\n<html lang="el">\n<head>\n<meta charset="utf-8">\n'
             '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n' + s)
    m = re.search(r'<body[^>]*>', s) or re.search(r'<(main|div class="wrap")[^>]*>', s)
    s = s[:m.end()] + '\n' + BACK + '\n' + s[m.end():]
    open(f"{OUT}/game_{c['id']}.html", 'w', encoding='utf-8').write(s)
    im = Image.open(c['paint']).convert('RGB')
    w = 1100; im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    im.save(f"{OUT}/img/{c['id']}.jpg", quality=80, optimize=True, progressive=True); c['h'] = im.height
def card(i, c):
    boards = ''.join(f'<li><span><b>{E(t)}.</b> {E(d)}</span></li>' for t, d in c['floors'])
    nums = ''.join(f'<li>{E(n)}</li>' for n in c['nums'])
    pick = '<span class="pick">Πρόταση</span>' if c.get('pick') else ''
    return f'''
<article class="card" id="{c['id']}">
  <a class="pic" href="game_{c['id']}.html" aria-label="Παίξε: {E(c['name'])}"><img src="img/{c['id']}.jpg" alt="{E(c['alt'])}" loading="{'eager' if i < 1 else 'lazy'}" width="1100" height="{c['h']}"></a>
  <div class="body">
    <div class="top"><span class="num">{i+1}</span><span class="src">{E(c['family'])}</span>{pick}</div>
    <h2>{E(c['name'])}</h2>
    <p class="hook">{E(c['hook'])}</p>
    <p class="lbl">Οι όροφοι</p>
    <ol class="boards">{boards}</ol>
    <p class="lbl">Πώς δένονται</p>
    <p class="grow">{E(c['links'])}</p>
    <ul class="nums">{nums}</ul>
    <p class="weak">{E(c['weak'])}</p>
    <a class="play" href="game_{c['id']}.html">Παίξε τον πύργο →</a>
  </div>
</article>'''
PC = ' class="p"'
toc = ''.join(f'<li><a href="#{c["id"]}"{PC if c.get("pick") else ""}><b>{i+1}</b>{E(c["name"])}</a></li>' for i, c in enumerate(cards))
note = open(S + '/page/note_t.html', encoding='utf-8').read()
tpl = open(S + '/page/towers4_tpl.html', encoding='utf-8').read()
open(OUT + '/index.html', 'w', encoding='utf-8').write(tpl.replace('<!--CARDS-->', ''.join(card(i, c) for i, c in enumerate(cards))).replace('<!--TOC-->', toc).replace('<!--NOTE-->', note))
print('ok', len(cards))
