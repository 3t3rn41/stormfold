"""Independent integer ruling of the published Stormfold input streams. Python 3.10+."""
import csv
from dataclasses import dataclass
from pathlib import Path
from sys import argv

COLUMNS="run tier round frame a b live clock freeze ax ay ah ar ad act_a age_a bx by bh br bd act_b age_b event victor end".split()
TIER={'A':0,'B':1,'C':2,'D':3,'E':0,'L':2,'W':2}
EXPECTED={**{'L%02d'%i:43 for i in range(11,24)},**{'W%02d'%i:43 for i in range(1,14)},
    'A1':324,'A2':383,'B1':344,'B2':452,'C1':125,'D1':66,'E1':488,'E2':434}
# First active tick counted from zero, last active tick inclusive, overall period, reach,
# nominal HP damage, guard wear, reaction ticks, horizontal force, frozen ticks.
RULE={'TIP':(6,8,20,98,9,8,12,4,3),'ARC':(18,21,43,139,22,21,21,8,5),'FLOOD':(10,14,36,158,28,30,25,10,6)}
LOCKED={'DOWN','CRACK','HURT','STAGGER'}
def insist(ok,msg):
    if not ok:raise ValueError(msg)
def clip(x,lo,hi):
    return min(hi,max(lo,x))

@dataclass
class Actor:
    x:int
    direction:int
    y:int=0
    speed:int=0
    drift:int=0
    hp:int=100
    guard:int=36
    rain:int=0
    stance:str='IDLE'
    progress:int=0
    recovery:int=0
    rest:int=0
    repair:int=0
    fresh:bool=False
    used:bool=False
    previous:int=0
    def pose(self,name,duration=0):
        self.stance,self.progress,self.recovery=name,0,duration
        self.fresh=self.used=False
    def show(self):
        return self.x,self.y,self.hp,self.guard,self.rain,self.stance,self.progress
    def act(self,key,other):
        new=key&~self.previous
        self.previous=key
        self.rest=max(0,self.rest-1)
        if self.repair:self.repair-=1
        elif self.stance!='COVER':self.guard=min(36,self.guard+1)
        if self.stance in LOCKED or self.stance in RULE:
            length=RULE[self.stance][2] if self.stance in RULE else self.recovery
            if self.progress<length:return
            self.pose('AIR' if self.y else 'IDLE')
        self.direction=1 if self.x<other.x else -1
        if key&32 and self.y==0 and self.guard>0:
            if self.stance!='COVER':
                self.pose('COVER')
                self.fresh=self.rest==0 and bool(new&32)
                self.rest=23
            return
        if self.stance=='COVER':self.pose('IDLE')
        if self.y==0 and new&4:
            self.speed=14
            self.pose('AIR')
        grounded=self.y==0 and self.speed<=0
        if grounded and new&64 and self.rain>=2:
            self.rain-=2
            self.pose('FLOOD')
        elif grounded and new&16:self.pose('ARC')
        elif new&8:self.pose('TIP')
        else:
            way=bool(key&2)-bool(key&1)
            self.x+=way*(4 if grounded else 3)
            name=('WALK' if way else 'IDLE') if grounded else 'AIR'
            if self.stance!=name:self.pose(name)
    def move(self):
        self.x+=self.drift
        self.drift-=int(self.drift>0)-int(self.drift<0)
        if self.stance=='FLOOD' and 5<=self.progress<=8:self.x+=self.direction*8
        if self.stance=='ARC' and 14<=self.progress<=17:self.x+=self.direction*2
        if self.y or self.speed:
            self.y+=self.speed
            self.speed-=1
            if self.y<=0:
                self.y=self.speed=0
                if self.stance=='AIR':self.pose('IDLE')
        self.x=clip(self.x,46,594)
    def contact(self,other):
        if self.stance not in RULE or self.used:return
        start,stop,_,length,raw,cost,*_=RULE[self.stance]
        if not start<=self.progress<=stop:return
        if not 0<(other.x-self.x)*self.direction<=length:return
        if not -63<=other.y-self.y<=(81 if self.stance=='ARC' else 40):return
        dmg=min(raw,other.hp)
        if other.stance!='COVER' or self.direction==other.direction:
            return self.stance,'HIT',dmg,0,self.direction
        if other.fresh and other.progress<=4:
            return self.stance,'CATCH',0,0,self.direction
        if other.guard<=cost:
            return self.stance,'BREAK',dmg,other.guard,self.direction
        return self.stance,'COVER',0,cost,self.direction

def rule_stream(name,rows):
    family=name[0]
    tier=TIER[family]
    rnd=1 if family in 'LW' else int(name[-1])
    r=56 if tier>=2 else 108
    players=[Actor(320-r,1),Actor(320+r,-1)]
    live=rest=0
    winner,end=-2,'PLAY'
    impacts=[]
    for frame,line in enumerate(rows,1):
        where=(name,frame)
        insist(len(line)==len(COLUMNS) and line[0]==name,where)
        a,b=map(int,line[4:6])
        insist(0<=a<=127 and 0<=b<=127 and end=='PLAY',where)
        if family in 'LW':
            onset=int(name[1:])
            chosen=(32 if frame>=onset else 0) if family=='L' else (4 if frame==onset else 0)
            insist(a==chosen and b==(16 if frame==1 else 0),('preset',where))
        if family=='E':insist(a==0,('hands off',where))
        events=[]
        if rest:rest-=1
        else:
            live+=1
            p,q=players
            p.act(a,q)
            q.act(b,p)
            p.move()
            q.move()
            if abs(p.y-q.y)<=63 and abs(p.x-q.x)<42:
                left,right=sorted(players,key=lambda obj:obj.x)
                mid=clip((left.x+right.x)//2,67,573)
                left.x=mid-21
                right.x=mid+21
            for i,c in enumerate((p.contact(q),q.contact(p))):
                if c is None:continue
                move,what,amount,wear,facing=c
                hit,victim=players[i],players[1-i]
                duration,kick,stop=RULE[move][-3:]
                victim.guard-=wear
                hit.used=True
                if what=='CATCH':
                    victim.rain=min(3,victim.rain+1)
                    victim.fresh=False
                    hit.pose('STAGGER',24)
                    hit.drift=-3*facing
                    stop=6
                elif what=='COVER':
                    victim.repair=58
                    victim.drift=3*facing
                    stop=3
                else:
                    victim.hp-=amount
                    victim.drift=kick*facing
                    if what=='BREAK':
                        victim.repair=71
                        victim.pose('CRACK',duration+11)
                    else:
                        victim.repair=50
                        victim.pose('HURT',duration)
                rest=max(rest,stop)
                events.append(f'{i}-{move}-{what}-{amount}-{wear}')
                impacts.append((frame,i,move,what))
            for actor in players:actor.progress+=1
            if min(p.hp,q.hp)==0 or live==2700:
                end='K.O.' if not p.hp*q.hp else 'TIME'
                winner=-1 if p.hp==q.hp else int(q.hp>p.hp)
                for actor in players:
                    if actor.hp==0:actor.pose('DOWN',100)
        expected=[name,tier,rnd,frame,a,b,live,2700-live,rest,*players[0].show(),*players[1].show(),'+'.join(events)or'NONE',winner,end]
        for field,got,want in zip(COLUMNS,line,expected,strict=True):
            if got!=str(want):raise ValueError((name,frame,field,got,want))
    insist(len(rows)==EXPECTED[name],('length',name))
    if family in 'AB':insist(winner==0 and end=='K.O.',name)
    if family=='E':insist(winner==1 and end=='K.O.',name)
    if family=='C':insist([e[3]for e in impacts]==['CATCH','CATCH','HIT'] and impacts[-1][2]=='FLOOD',name)
    if family=='D':insist([e[3]for e in impacts]==['COVER','BREAK'],name)
    if family=='L':
        t=int(name[1:])
        result='COVER' if t<15 else ('CATCH' if t<=19 else 'HIT')
        insist(impacts==[(19,1,'ARC',result)],name)
    if family=='W':
        t=int(name[1:])
        insist(impacts==([(22 if t==1 else 19,1,'ARC','HIT')] if t in (1,13) else []),name)
    return len(impacts)

def verify(table):
    insist(table and table[0]==COLUMNS,'columns')
    streams={}
    for row in table[1:]:
        insist(row and row[0] in EXPECTED,'stream')
        streams.setdefault(row[0],[]).append(row)
    insist(list(streams)==list(EXPECTED),'roster')
    count=sum(rule_stream(k,v)for k,v in streams.items())
    return count

def corruption(table):
    changes=[('L15',15,'a','0'),('L15',19,'ad','2'),('L14',19,'ar','36'),
             ('L20',19,'ah','100'),('W02',20,'ay','77'),('W01',22,'event','NONE'),
             ('A1',324,'victor','1'),('C1',125,'bh','100'),('D1',66,'event','NONE'),
             ('B1',1,'clock','2700'),('E2',434,'end','PLAY'),('L15',19,'freeze','0')]
    for name,frame,column,wrong in changes:
        row=next(r for r in table if r[0]==name and int(r[3])==frame)
        pos=COLUMNS.index(column)
        before=row[pos]
        insist(before!=wrong,'control has no change')
        row[pos]=wrong
        try:verify(table)
        except ValueError:pass
        else:raise ValueError(('missed error',name,frame,column))
        finally:row[pos]=before
    return len(changes)
if __name__=='__main__':
    csv_path=Path(argv[1]) if len(argv)>1 else Path(__file__).with_name('replay.csv')
    with csv_path.open('r',encoding='utf-8',newline='') as source:table=list(csv.reader(source))
    contacts=verify(table)
    print('CHECK contacts',contacts,'independent time, motion, strike, guard, rain and result')
    rejected=corruption(table)
    print('RESULT PASS | Stormfold referee |',len(table)-1,'ticks |',len(EXPECTED),'streams |',rejected,'faults rejected')
