#!/usr/bin/env python3
# tools/else.py   lines where an "else" may belong to another "if" than it looks like: several ifs in one line and an else under it (it belongs to the LAST if of the line)
import re,glob
for p in sorted(glob.glob('**/*.gd',recursive=True)):
    if p.startswith(('old/','looks/')): continue
    L=open(p).read().split('\n')
    for i in range(len(L)-1):
        a=L[i];b=L[i+1];t=re.match(r'\t*',a)[0]
        if re.match(r'\t*(else|elif)\b',b) and re.match(r'\t*',b)[0]==t:
            c=re.sub(r'"[^"]*"','""',a.split('#')[0]);n=len(re.findall(r'(?:^|[:;]|\belif\b)\s*(?:if)\b',c))+(1 if re.match(r'\t*elif',c) else 0)
            if n>1 and re.search(r':\s(?:.*[;:])?\s*if\b',c): print(f"{p}:{i+1}: {a.strip()[:230]}\n      {b.strip()[:90]}")
