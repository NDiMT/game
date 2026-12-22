import sys,json,base64,os
mode=sys.argv[1]   # dev: files beside the page; one: all in one file
A={'ps':'ps.webp','pa':'pa.webp','fig':'fig_s.png','ione':'ione.webp','lock_s':'lock_s.webp','lock_a':'lock_a.webp'}
for p in 'ufh':
    for k in 'sa': A[f'arm_{p}_{k}']=f'arm_{p}_{k}.webp'
if os.path.exists('g/fish.webp'): A['fish']='fish.webp'
if os.path.exists('g/theme.mp3'): A['theme']='theme.mp3'
mt={'webp':'image/webp','png':'image/png','mp3':'audio/mpeg','mp4':'video/mp4'}
D={k:(v if mode=='dev' else 'data:%s;base64,%s'%(mt[v.split('.')[-1]],base64.b64encode(open('g/'+v,'rb').read()).decode())) for k,v in A.items()}
if 'fish' in A: D['fishuv']=json.load(open('g/fishuv.json'))
h=open('page.html').read().replace('/*RULES*/',open('rules.js').read()).replace('/*ASSETS*/',json.dumps(D))
o='g/dev.html' if mode=='dev' else 'wake.html'; open(o,'w').write(('<!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">' if mode=='dev' else '')+h); print(o,round(len(h)/1e6,2),'MB')
