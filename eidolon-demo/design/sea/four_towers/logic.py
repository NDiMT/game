# the five trials as pure logic: one set of numbers (heights in metres). make.py adds the space.
H=dict(door1=1.0, stop1=4.8, door2=6.0, low2=5.7, top2=12.3, door3=9.0, ubot=9.0, urim=10.1, ledge3=11.8, door4=14.4, vbot=14.8, vrim=18.0, door5=17.6, balcony5=20.0, crown=22.1, stop5=23.0, gate=23.3)
SEA=[-2.0,25.0]
def board():
    h=H; r=lambda v:round(v,2)
    pools={'U':{'rim':h['urim'],'bottom':h['ubot']},'V':{'rim':h['vrim'],'bottom':h['vbot']},'X':{'rim':h['crown'],'bottom':h['door5']}}
    d3,d4,d5=h['door3'],h['door4'],h['door5']
    movers={
     'raft1':{'kind':'float','low':-0.9,'top':h['stop1']},
     'raft2':{'kind':'float','low':h['low2'],'top':h['top2']}, 'lift2':{'kind':'counter','of':'raft2','low':h['low2'],'top':h['top2']},
     'raft3':{'kind':'float','low':r(h['ubot']+.3),'top':h['ledge3'],'pool':'U'}, 'lift3':{'kind':'counter','of':'raft3','low':r(d4-(h['ledge3']-h['ubot']-.3)),'top':d4},
     'float4':{'kind':'float','low':r(h['vbot']+.3),'top':r(h['vrim']+.3),'pool':'V'}, 'lift4':{'kind':'counter','of':'float4','low':d4,'top':d5},
     'raft5':{'kind':'float','low':r(d5+.3),'top':h['stop5'],'pool':'X'}, 'lift5':{'kind':'counter','of':'raft5','low':d5,'top':h['crown']}}
    P={'door1':{'y':h['door1'],'door':True},'raft1':{'on':'raft1'},'step1':{'y':h['stop1']},'door2':{'y':h['door2'],'door':True},
       'raft2':{'on':'raft2'},'walk2a':{'y':h['top2']},'walk2b':{'y':h['top2']},'lift2':{'on':'lift2'},'door3':{'y':d3,'door':True},
       'raft3':{'on':'raft3'},'ledge3':{'y':h['ledge3']},'upper3':{'y':d4},'lift3':{'on':'lift3'},'door4':{'y':d4,'door':True},
       'court4':{'y':d4},'foot4':{'y':d4},'niche4':{'y':d4,'door':True},'lift4':{'on':'lift4'},'door5':{'y':d5,'door':True},
       'lift5':{'on':'lift5'},'landing5':{'y':d5},'balcony5':{'y':h['balcony5']},'crown5':{'y':h['crown']},'raft5':{'on':'raft5'},'gate':{'y':h['gate']}}
    ways=[('door1','raft1'),('raft1','step1',{'ruin':h['stop1']}),('step1','door2'),
      ('door2','raft2'),('raft2','walk2a'),('walk2a','walk2b',{'ruin':h['top2']}),('walk2b','lift2'),('lift2','door3'),
      ('door3','raft3'),('raft3','ledge3'),('ledge3','lift3'),('ledge3','upper3'),('upper3','lift3'),('lift3','door4'),
      ('door4','court4'),('court4','foot4',{'gate':{'of':'float4','max':r(h['vbot']+.3+.8)}}),('foot4','niche4'),('foot4','lift4'),('lift4','door5'),
      ('door5','lift5'),('lift5','landing5'),('landing5','balcony5'),('balcony5','lift5'),('lift5','crown5'),('crown5','raft5'),('raft5','gate',{'ruin':h['stop5'],'pool':'X'})]
    ways=[dict(a=w[0],b=w[1],**(w[2] if len(w)>2 else {})) for w in ways]
    sl={'door3':'U','ledge3':'U','court4':'V','lift4':'V','landing5':'X'}
    return pools,movers,P,ways,sl
T=[('1',['door1','raft1','step1','door2'],['raft1'],[],-1.2),
   ('2',['door2','raft2','walk2a','walk2b','lift2','door3'],['raft2','lift2'],[],4.8),
   ('3',['door3','raft3','ledge3','upper3','lift3','door4'],['raft3','lift3'],['U'],8.6),
   ('4',['door4','court4','foot4','niche4','lift4','door5'],['float4','lift4'],['V'],9.0),
   ('5',['door5','lift5','landing5','balcony5','crown5','raft5','gate'],['raft5','lift5'],['X'],14.0)]
def trials(sea=None):
    pools,movers,P,ways,sl=board(); out=[]
    for n,pl,mv,po,s0 in T:
        out.append({'name':n,'sea':(sea or SEA)+[s0],'start':pl[0],'goal':pl[-1],'full':po,'pools':{k:pools[k] for k in po},'movers':{k:movers[k] for k in mv},'places':{k:P[k] for k in pl},
          'ways':[w for w in ways if w['a'] in pl and w['b'] in pl],'sluices':{k:v for k,v in sl.items() if k in pl and v in po}})
    return out
def whole():
    pools,movers,P,ways,sl=board()
    return {'name':'whole','sea':SEA+[-1.2],'start':'door1','goal':'gate','full':['U','V','X'],'pools':pools,'movers':movers,'places':P,'ways':ways,'sluices':sl}
if __name__=='__main__':
    import json; json.dump({'trials':trials()},open('t.json','w')); json.dump(whole(),open('w.json','w'))
