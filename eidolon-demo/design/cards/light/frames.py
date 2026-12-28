import json
B=['+  - Q- .','o abc -']  # unused
rows0=["+ - Q - .","o a b c -","+ - - - .","- d - e -","f o + - .","- + . . ."]
rows1=["+ - Q - .","o a b c -","+ + C + .","- d + e -","f o + - .","- + . . ."]
rows2=["+ - Q - .","o + + . .","+ + C + .","- + + . .","f o + . .","- + . . ."]
TH=dict(a=('welcome',1.2),b=('veiled',1.35),c=('standing',1.3),d=('seated',1.12),e=('unfinished',1.25),f=('kneeling',1.0))
MY=[('goddess',1.3),('standing',1.3)]
col={"plinth":"cfc6d6","plinth2":"a79fbd","tileA":"efe8e6","tileB":"e2d9de","sea":["8f93b8",0.12],
"mine":["f6e3c6",0.45,0.10],"theirs":["55618f",0.5,0.05],"going":["d9b27e",0.45,0.35],"bm":"c98350","bt":"343b63","bg":"c9923f",
"gold":["ffcf73",0.5,0.75],"blue":["7f93d6",0.5,0.42]}
for n,rows in enumerate((rows0,rows1,rows2)):
    st=dict(size=[5,6],pitch=52,wide=5.75,shift=-.42,sky="b6b2d6",amb=.62,sun=2.6,colors=col,marks=[],statues=[],looks=[])
    k=0
    for r,row in enumerate(rows):
        for x,c in enumerate(row.split()):
            y=5-r
            if c in '+-': st['marks'].append([x,y,'gold' if c=='+' else 'blue'])
            elif c=='Q': st['statues'].append(dict(m='guardian',at=[x,y],to='down',mat='theirs',base='bt',h=2.0))
            elif c=='C': st['statues'].append(dict(m='colossus',at=[x,y],to='up',mat='mine',base='bm',h=1.85))
            elif c=='o': m,h=MY[k%2]; k+=1; st['statues'].append(dict(m=m,at=[x,y],to='up',mat='mine',base='bm',h=h))
            elif c in TH:
                go=n==1 and c in 'acde'; m,h=TH[c]; st['statues'].append(dict(m=m,at=[x,y],to='down',mat='going' if go else 'theirs',base='bg' if go else 'bt',h=h,turn=(-14 if x<2 else 14) if go else 0,lift=.0))
    json.dump(st,open(f'st{n}.json','w'))
