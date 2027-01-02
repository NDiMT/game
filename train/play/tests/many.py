import sys,glob,json,collections,re
d=collections.defaultdict(list);bad=collections.Counter()
for f in glob.glob(sys.argv[1]+'/*'):
    for l in open(f,errors='replace'):
        if l.startswith('JSON '): q=json.loads(l[5:]);d[q['n']].append(q)
        elif re.search('ERROR|NEVER',l): bad[l.strip()[:200]]+=1
for n,l in sorted(d.items()):
    l.sort(key=lambda q:q['seed']);w=[q for q in l if q['won']];h=collections.Counter();s=collections.Counter();k=collections.Counter()
    for q in l:
        for a,b in q['harm'].items():h[a]+=b
        for a,b in q['spent'].items():s[a]+=b
        for a,b in q['did'].items():k[a]+=b
    H=sum(h.values()) or 1;S=sum(s.values()) or 1;m=lambda v:round(sum(v)/max(1,len(v)),1)
    print(f"n={n} skill {sys.argv[2]}: won {len(w)}/{len(l)} ({100*len(w)//len(l)}%)  winners {m([q['time']/60 for q in w])} min ({', '.join(str(round(q['time']/60,1)) for q in w)})  lost in {', '.join(q['fight']+'@'+str(q['col']) for q in l if not q['won'])}")
    print(f"    hull left {m([q['hull'] for q in w])}  hearts lost {m([q['hurt'] for q in l])} falls {m([q['falls'] for q in l])} shelf {m([q['shelf'] for q in w])} cogs {m([q['cogs'] for q in l])}  harm {int(H/len(l))}: {', '.join(f'{a} {100*b//H}%' for a,b in h.most_common(9))}")
    print(f"    time: {', '.join(f'{a} {100*b//S}%' for a,b in s.most_common(9))}  did a run: {', '.join(f'{a} {b/len(l):.0f}' for a,b in k.most_common(14))}")
for a,b in bad.most_common(6):print(b,a)
