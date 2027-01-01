import csv, re, math, hashlib, sys
from pathlib import Path
from collections import defaultdict, Counter, OrderedDict
from types import SimpleNamespace as Obj
here=Path(__file__).resolve().parent
repo=here.parent.parent
def data(n):
 return [l.strip().split('|') for l in (here/(n+'.txt')).read_text('utf-8-sig').splitlines() if l.strip()]
sets=data('sets');ends=data('ends');core=data('core');props=sum(data('props'),[]);initial=sum(data('initials'),[]);weekly=sum(data('special'),[])
assert len(props)==len(sets)==len(ends)==100 and len(core)==23 and len(initial)==26
assert all(len(e)==4 for e in ends+sets) and all(len(e)==10 for e in core)
raw=list(csv.reader((here/'lines.tsv').open(encoding='utf-8-sig'),delimiter='\t'))
catalogue={r['Bar'] for r in csv.DictReader((repo/'Research/Culture/Choreography.csv').open(encoding='utf-8-sig'))}
rows=[];topics=[];extra=[];sections=OrderedDict();original={};wk=0
for i,(source,num,subject,variant,bar,tiers,lo,hi) in enumerate(raw):
 r=Obj(i=i,source=source,num=int(num),topic=subject,variant=variant,bar=bar,tiers=tiers,lo=int(lo),hi=int(hi),leg='5' in tiers,reg=tiers!='5',mode='SET')
 r.key=int.from_bytes(hashlib.blake2s(bar.encode(),digest_size=5).digest(),'big')
 if variant!='-':
  r.code='V%03d'%(i-10675)
  tag='Initials' if len(variant)==1 else variant
  if tag not in extra:extra.append(tag)
  r.sec='v%02d'%extra.index(tag)
  r.base=original[subject,source,r.num]
 elif source=='remix':
  r.code='R%05d'%r.num
  r.sec='r%02d'%((r.num-1)//100)
  r.slot=(r.num-1)//100
  r.target=r.slot//10*10+(r.num-1)%100//10
  r.end=r.slot//10*10+(r.num-1)%10
  r.prop=props[r.target]
 else:
  r.code='C%03d'%(i+1)
  if subject not in topics:topics.append(subject)
  r.sec='c%02d'%topics.index(subject)
  original[subject,source,r.num]=r
  if source=='weekly':r.weekly=weekly[wk];wk+=1
 if source!='remix':r.top=topics.index(subject)
 if not r.reg:r.mode='ONLY'
 rows.append(r);sections.setdefault(r.sec,[]).append(r)
assert {r.bar for r in rows if r.variant=='-'}==catalogue
assert len(rows)==len({r.bar for r in rows})==11457 and len(topics)==23 and len(extra)==29
assert len([r for r in rows if r.leg])==10052
# Deliberately favour concrete triggers for the special categories.
modes={'SET':9737,'STAGE':802,'CROWD':573,'BLOOPER':344,'ONLY':1}
fixed={}
def weight(r,mode):
 t=r.bar.lower()
 matches={'CROWD':['crowd','front row','fan club','fans','single cheer','whole room','seat','concert','volunteer','comment','encore','chat','followers','follow','audience','wave','laugh','your squad','sold out','on sale'],
 'STAGE':['stage','speakers','sound check','drum','bass','mic check','whole show','beat','round','at showtime','your track','soundtrack','volume','your demo','the band','your remix','headphone','my vinyl','dance','your emote','guitar','drums'],
 'BLOOPER':['staring','snooze','glitch','missed','slipped','fell flat','tripped','trips','trouble','receipt','replay','forgot','clown','script','rewrite','the skip','messed','shoot','wrong','get lost','extras','backwards','autocorrect','face-planted']}
 return sum(int(x in t) for x in matches[mode])+(r.key%997)/997
for m in ('CROWD','BLOOPER','STAGE'):
 candidates=[r for r in rows if r.mode=='SET' and not ('reruns 24/7' in r.bar or r.topic=='Couch Potato' and r.num==3 or (r.topic=='Username Pun' and r.num==1))]
 for r in sorted(candidates,key=lambda r:weight(r,m),reverse=True)[:modes[m]]:r.mode=m
assert Counter(r.mode for r in rows)==modes
pages=[];first={};secpage={}
for key,group in sections.items():
 n=math.ceil(len(group)/5)
 first[key]=len(pages)
 for j in range(n):
  chunk=group[round(j*len(group)/n):round((j+1)*len(group)/n)]
  p=Obj(key=key,rows=chunk,number=j+1,total=n,ix=len(pages))
  pages.append(p)
  for r in chunk:r.page=p.ix
  if key.startswith('r'):assert len({r.target for r in chunk})==1
cats=['Places','People','Animals','Objects','Online']
groups=['Light & night','Snow & motion','Heat & rhythm','Time & rhyme','Crowns & crowds','Rain & travel','Tracks & returns','Distance & sound','Sand & bands','Ground & sound']
titles=['Looks & outfit']*5+['General bars']*4+['Dark humour']*4+['Gaming & tech']*4+['Food & habits']*3+['Name flips & rebuttals']*3
callitems=['a little jump rope','a folding map','a brass hourglass','a spotted paw print','a shopping basket','a striped film reel','a barber comb','a sneaker','a striped sock','a yardstick','a price tag','a chess king','a broom','a foam hand','a tiny crown','a fading poster','a sheet ghost','a profile card','a dusty plaque','a ping meter','a foam target','a script roll','a controller','a fries carton','a remote','a wallet','a letter tile','a return stamp','a mirror']
priors=['a warmup','a travel guide','a history lesson','a zoo tour','a shopping list','a highlight reel']+topics
callbacks=dict(zip(priors,callitems));assert len(callbacks)==29
perspectives=[
 'Rack focus from the mic.', 'Pan with the rival.', 'Dolly past the MC.', 'Tilt up from the floor.', 'Track the MC’s eyeline.', 'Start close. Pull wide.', 'Look over the rival’s shoulder.', 'Sweep in from the left.', 'Whip from hand to prop.', 'Cut on the MC’s nod.', 'Hold a side view.', 'Push between the rivals.', 'Drop from overhead.', 'Orbit a quarter turn.', 'Follow the pointing hand.', 'Punch in on the rhyme.', 'Glide along the floor.', 'Frame both faces low.', 'Pan across the gap.', 'Follow the mic tip.']
body=['The rival freezes.','The MC leans in.','The rival blinks twice.','The MC shrugs.','The rival hides a grin.','Both turn to camera.','The MC steps aside.','The rival checks the mic.','The MC nods once.','The rival backs up.','The MC tips the mic.','The rival folds both arms.','The MC mimes a rewind.','The rival looks away.','The MC holds the pose.','The rival looks down.']
stage=['The riser splits on the kick.','A floor panel springs up.','The bass cones buckle.','The DJ freezes the decks.','A spotlight pins the rival.','The mic stand recoils.','Floor LEDs split down the middle.','A trapdoor flips open.','The DJ drops the fader.','The floor kicks like a drum.']
audience=['A fan lifts it over the rail.','Front-row hands pass it along.','Fans duck in a ripple.','Cut to a fan’s double take.','The back row pulls it into view.','A fan points down the aisle.','A fan leaps onto a seat.','A wave starts at the barrier.','Two fans hold up a frame.','A fan mimics the rival.']
bloop=['A slate interrupts the take.','The camera briefly tips sideways.','A boom mic drops into view.','A runner trips over the slate.','The MC breaks character.','The backdrop rolls up too soon.','A prop hand waves from below.','A cue card falls into frame.','The camera overshoots and pans back.','The clapboard shuts too early.']
mood=['Dry pause','Quick pickup','Low and sly','Deadpan','Pitch up','Soft setup','Teasing lilt','Hit hard','Bounce','Hold back','Sharp attack','Rising dare']
react=['a gasp rolls left','one clap, then a roar','the rail shakes','a low “ooh” swells','the balcony laughs','fans echo the beat','a wave of hands','one gasp, then cheers','the front row jumps','fans lean back','a ripple of chuckles','two claps and a yell','the back row stands','the crowd howls']
taglines=['The news ripples through three rows.','The rival bows through a sliding door.','The front row springs up.','Spin the backdrop to reveal the trick.','A needle stamps the moment onto vinyl.','Pull out to reveal the opening titles.']
clips=['pan to the seats','track the exit','rise over the rail','roll the frame','zoom to the groove','pull past the curtain']
def cast(r):
 k=r.key
 return mood[k%len(mood)],react[k//43%len(react)],perspectives[k//29%len(perspectives)],body[k//79%len(body)]
def seconds(r):
 return ('%.2f'%(r.lo/1000))+('–%.2f'%(r.hi/1000) if r.hi!=r.lo else '')+' s'
def clean(s):
 return s.replace('..','.').replace('!.','!').replace('?.','?').replace('  ',' ').strip()
def note(r):
 k=r.key
 mode=r.mode
 inf,reply,cam,act=cast(r)
 def block(prop):
  if mode=='STAGE':return stage[k//23%10]
  if mode=='CROWD':
   return (audience if prop else audience[2:4]+audience[5:])[k//59%(10 if prop else 7)]
  if mode=='BLOOPER':return bloop[k//97%10]
  return act
 if mode=='CROWD':reply=['fans jump together','both rows stamp','the aisle erupts','hands hit the rail','a howl spreads'][k%5]
 if mode=='BLOOPER':reply=['a snort, then laughter','the DJ cracks up','the crowd giggles','fans double over'][k%4]
 if r.source=='remix':
  place,opener,realm,top=sets[r.slot]
  a,b,sfx,punch=ends[r.end]
  obj='The '+r.prop
  move=cam+' '+obj+' '+a+' '+block(True)
  special=obj+' '+b+' '+body[(k//79+7)%len(body)]
  return move,special,inf,punch,sfx,reply
 place,lead,s1,s2,a,b,realm,special,flip,sfx=core[r.top]
 line=r.bar.rstrip("!.?").split(', ')
 tag=''
 if r.source=='base' and r.num==1:
  if r.top==20:
   symbol=r.bar.split('with ')[1][0]
   move='The MC spins a brass '+symbol+' tile. '+initial[ord(symbol)-65]
  else:move=lead
 elif r.source=='extra':
  move=flip
 elif r.source=='weekly':
  move=r.weekly
  sfx=['Ice crack','Clock bell','Grill hiss','Ring bell'][r.num-1]
 else:
  if r.source=='base':x,y={2:(1,1),3:(2,2),4:(1,2)}[r.num]
  else:
   x,y,z=map(int,str(r.num))
   tag=taglines[z-1];cam=cam[:-1]+', then '+clips[z-1]+'.'
  start,finish=(s1 if x==1 else s2),(a if y==1 else b)
  if r.top==21:
   item=callbacks[r.variant if r.variant!='-' else 'Easy Win']
   start=('The MC stamps a parcel bearing '+item+'.' if x==1 else 'The rival serves '+item+' on a tray.')
   if y==1:finish='The MC bats it back into the rival’s hands.'
   if x==1 and y==2:finish='The parcel springs back and tips the rival into a bow.'
   special='Track '+item+' around a tiny planet. It catches the tray from behind and tips the rival into a bow.'
  if r.top==16 and x==2 and y==2:special='Dive into the controller as two batteries leap onto a getaway train before the stick can catch them.'
  if r.top==17 and x==2 and y==2:special='Circle a giant grill as a bottle writes the final word in a fountain of sauce above the drive-through.'
  move=' '.join([start,finish,tag]).strip()
 if r.reg:
  if mode=='SET':move=place+'. '+move
  else:move=move+' '+block(False)
 else:move=lead
 punch=' '.join(line[1 if len(line)>1 else 0].split()[-2:])
 if punch.split()[0].lower() in ('a','the','and','its','your','to','my','an','of','in','from','it'):punch=punch.split()[-1]
 if r.top==21 and r.variant!='-':punch=r.variant
 if r.source=='arrangement' and r.num%10==3:reply='a rising cheer'
 if r.top==17 and r.num==1:special='A giant drive-through clock races through a day. Its hatches bury both MCs in fries, then reset.'
 return clean(cam+' '+move),realm+'. '+special,inf,punch,sfx,reply
if __name__=='__main__':
 print(len(rows),len(pages),len(sections), Counter(x.mode for x in rows))
 directions=[note(r) for r in rows]
 print('lengths',[max(len(x[i]) for x in directions) for i in range(6)],'distinct',len(set(directions)))
 print('core',[(r.code,r.topic) for r in rows if r.num==1 and r.source=='base' and r.variant=='-'])
 for i in (0,1,2,3,520,676,3141,10054,11456):print(rows[i].code,rows[i].mode,note(rows[i]))
