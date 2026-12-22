import base64,json
D='ptoy/'; a={}
for k in 'ABCD': a['s'+k]=('s%s.jpg'%k);a['a'+k]='a%s.jpg'%k;a['z'+k]='z%s.png'%k
a.update(plate='plate.png',ione='ione.png',islet='islet.jpg',hand='hand.png',theme='theme.mp3')
mt={'jpg':'image/jpeg','png':'image/png','mp3':'audio/mpeg'}
j={k:'data:%s;base64,%s'%(mt[f.split('.')[-1]],base64.b64encode(open(D+f,'rb').read()).decode()) for k,f in a.items()}
h=open(D+'tpl.html').read().replace('/*ASSETS*/',json.dumps(j)); open('sea_toy.html','w').write(h); print(len(h)/1e6,'MB')
