# the ten towers on one page: the first five (the agents' towers) and the five of cunning (metis), each playable
import re, json, html, os
from PIL import Image
A = '/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/agents'
OUT = A + '/page/towers10'
os.makedirs(OUT + '/img', exist_ok=True)
BACK = ('<a class="ideas-back" href="./" onclick="if(history.length>1){history.back();return false;}" '
        'style="display:inline-block;margin:0 0 6px;color:#b9a9b9;font:500 13px Inter,system-ui,sans-serif;'
        'text-decoration:none;border:1px solid #4b3d52;border-radius:999px;padding:5px 12px;">← Οι πύργοι</a>')
first = json.load(open(A + '/page/tcards.json', encoding='utf-8'))
for c in first:
    c['src'] = f"{A}/{c['dir']}/tower/play_tower.html"; c['paint'] = f"{A}/page/tpaint/paint_{c['id']}.png"
metis = json.load(open(A + '/page/mcards.json', encoding='utf-8'))
E = html.escape
for c in first + metis:
    s = open(c['src'], encoding='utf-8').read()
    if not s.lstrip().lower().startswith('<!doctype'):
        s = ('<!doctype html>\n<html lang="el">\n<head>\n<meta charset="utf-8">\n'
             '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n' + s)
    m = re.search(r'<body[^>]*>', s) or re.search(r'<(main|div class="wrap")[^>]*>', s)
    s = s[:m.end()] + '\n' + BACK + '\n' + s[m.end():]
    open(f"{OUT}/tower_{c['id']}.html", 'w', encoding='utf-8').write(s)
    im = Image.open(c['paint']).convert('RGB')
    w = 1100; im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    im.save(f"{OUT}/img/{c['id']}.jpg", quality=80, optimize=True, progressive=True)
    c['h'] = im.height
def card(i, c):
    nums = ''.join(f'<li>{E(n)}</li>' for n in c['nums'])
    rows = ''.join(f'<div class="kv"><dt>{E(t)}</dt><dd>{E(v)}</dd></div>' for t, v in c['rows'])
    pick = '<span class="pick">Πρόταση</span>' if c.get('pick') else ''
    return f'''
<article class="card" id="{c['id']}">
  <a class="pic" href="tower_{c['id']}.html" aria-label="Παίξε: {E(c['name'])}"><img src="img/{c['id']}.jpg" alt="{E(c['alt'])}" loading="{'eager' if i < 1 else 'lazy'}" width="1100" height="{c['h']}"></a>
  <div class="body">
    <div class="top"><span class="num">{i+1}</span><span class="src">{E(c['base'])}</span>{pick}</div>
    <h2>{E(c['name'])}</h2>
    <p class="hook">{E(c['hook'])}</p>
    <dl>{rows}</dl>
    <ul class="nums">{nums}</ul>
    <a class="play" href="tower_{c['id']}.html">Παίξε τον πύργο →</a>
  </div>
</article>'''
for c in first: c['base'] = 'από «' + c['base'] + '»'
allc = first + metis
SEC1 = '''
  <section class="sec" id="first"><h2 class="sec">Οι πρώτοι πέντε</h2>
  <p class="secsub">Ένας μηχανισμός ο καθένας, από τους δέκα γρίφους, χτισμένος σε όλο το ύψος ενός πύργου.</p></section>'''
SEC2 = '''
  <section class="sec" id="metis"><h2 class="sec">Οι πέντε της μήτιδος</h2>
  <p class="secsub">Πιο σύνθετοι. Ο καθένας δένει δύο ή τρεις μηχανισμούς που ο παίκτης ήδη ξέρει από το παιχνίδι: τα αγάλματα που κινούνται πίσω από την πλάτη της, το φως με τους καθρέφτες, το βλέμμα της Γοργούς που μαρμαρώνει, τα φρεάτια. Τους δένει έτσι ώστε η απειλή του ενός να γίνεται εργαλείο του άλλου, από όροφο σε όροφο, όπως η μήτις του Οδυσσέα. Σχεδιασμένοι με το χέρι, ένας όροφος μια ιδέα, πάνω σε μία κοινή μηχανή.</p></section>'''
body = SEC1 + ''.join(card(i, c) for i, c in enumerate(first)) + SEC2 + ''.join(card(len(first) + i, c) for i, c in enumerate(metis))
PC = ' class="p"'
toc = ''.join(f'<li><a href="#{c["id"]}"{PC if c.get("pick") else ""}><b>{i+1}</b>{E(c["name"])}</a></li>' for i, c in enumerate(allc))
tpl = open(A + '/page/towers10_tpl.html', encoding='utf-8').read()
open(OUT + '/index.html', 'w', encoding='utf-8').write(tpl.replace('<!--CARDS-->', body).replace('<!--TOC-->', toc).replace('<!--N-->', str(len(allc))).replace('<!--N1-->', str(len(first))))
print('ok', len(first), len(metis))
