extends RefCounted
# Stormfold / deterministic, velocity in pixels per fixed tick, positive Y up.
const WEST=1
const EAST=2
const HOP=4
const TIP=8
const ARC=16
const FAN=32
const FLOOD=64
const HOURS=2700
const EDGE=46
const HP=100
const RIBS=36
const OPEN=5
const DROP_LIMIT=3
const COST=2
# windup, active, full length, reach, damage, guard wear, stun, impulse, hit stop
const MOVES={
	"TIP":[6,3,20,98,9,8,12,4,3],
	"ARC":[18,4,43,139,22,21,21,8,5],
	"FLOOD":[10,5,36,158,28,30,25,10,6]}
const LABELS=["IDLE","WALK","AIR","COVER","TIP","ARC","FLOOD","HURT","CRACK","STAGGER","DOWN"]
var team=[]
var clock=HOURS
var live=0
var age=0
var freeze=0
var finish=""
var victor=-2
var report=[]
var changes=[]
var pulse=[0,0]
var label=["",""]
var last=[0,0]
var cpu_due=0
var plan=0
var mode=0
var ai_key=0
var defend=0
var round_no=0

func person(id,x):
	return {"id":id, "x":x, "y":0, "vy":0,"vx":0,"face":1 if id==0 else -1, "hp":HP, "ribs":RIBS, "dew":0,
		"act":"IDLE", "t":0,"lock":0,"spent":false,"perfect":false,"cool":0,"regen":0,"chain":0,"chain_end":0,
		"pace":0, "touch":{}, "brace":{}, "lift":0, "splash":0, "delta":0, "step":false, "trot":0,
		"feet":[Vector2(x-16*(1 if id==0 else -1),0),Vector2(x+16*(1 if id==0 else -1),0)],
		"stats":{"damage":0,"tip":0,"arc":0,"flood":0,"catch":0,"cover":0,"break":0,"jump":0,"best":0,"spent":0}}

func _init(tier=0,wave=1,spacing=216):
	mode=tier
	round_no=wave
	team=[person(0,320-(spacing>>1)),person(1,320+(spacing>>1))]
	for p in team:p["nearby"]={"dx":abs(team[0].x-team[1].x),"height":0,"mode":"IDLE","age":0}
	plan=(wave-1)*2

func say(who,text):
	pulse[who]=38
	label[who]=text

func set_act(p,a,k=0):
	p.act=a
	p.t=0
	p.lock=k
	p.spent=false
	p.perfect=false

func locked(p):
	return p.act in ["HURT","CRACK","STAGGER","DOWN"]

func delay(p):
	if p.act not in MOVES:return -1
	return MOVES[p.act][0]-p.t

func affordable(p):
	return p.dew>=COST and p.y==0

func accept(p,foe,held,pressed):
	if p.cool>0:p.cool-=1
	if p.regen>0:p.regen-=1
	elif p.act!="COVER":p.ribs=mini(RIBS,p.ribs+1)
	if p.chain_end>0:p.chain_end-=1
	else:p.chain=0
	if locked(p) and p.t>=p.lock:set_act(p,"AIR" if p.y else "IDLE")
	if p.act in MOVES and p.t>=MOVES[p.act][2]:set_act(p,"AIR" if p.y else "IDLE")
	if locked(p) or p.act in MOVES:return
	p.face=1 if p.x<foe.x else -1
	var move=int(bool(held&EAST))-int(bool(held&WEST))
	if p.y==0 and held&FAN and p.ribs>0:
		if p.act!="COVER":
			set_act(p,"COVER")
			p.perfect=(p.cool==0 and (pressed&FAN)!=0)
			p.cool=23
		return
	if p.act=="COVER":set_act(p,"IDLE")
	if p.y==0 and pressed&HOP:
		p.vy=14
		p.stats.jump+=1
		set_act(p,"AIR")
	if pressed&FLOOD and affordable(p) and p.vy<=0:
		p.dew-=COST
		p.stats.spent+=COST
		set_act(p,"FLOOD")
	elif pressed&ARC and p.y==0 and p.vy<=0:set_act(p,"ARC")
	elif pressed&TIP:set_act(p,"TIP")
	elif p.y>0 or p.vy>0:
		p.x+=move*3
		if p.act!="AIR":set_act(p,"AIR")
	elif move:
		p.x+=move*4
		if p.act!="WALK":set_act(p,"WALK")
	elif p.act!="IDLE":set_act(p,"IDLE")

func travel(p):
	p.x+=p.vx
	p.vx-=signi(p.vx)
	if p.act=="FLOOD" and p.t in [5,6,7,8]:p.x+=p.face*8
	if p.act=="ARC" and p.t>=14 and p.t<18:p.x+=p.face*2
	if p.y>0 or p.vy!=0:
		p.y+=p.vy
		p.vy-=1
		if p.y<=0:
			p.y=0
			p.vy=0
			if p.act=="AIR":set_act(p,"IDLE")
	p.x=clampi(p.x,EDGE,640-EDGE)

func separate():
	var a=team[0]
	var b=team[1]
	if absi(a.y-b.y)>63 or absi(b.x-a.x)>=42:return
	if b.x<a.x:
		a=team[1]
		b=team[0]
	var mid=clampi((a.x+b.x)>>1,EDGE+21,640-EDGE-21)
	a.x=mid-21
	b.x=mid+21

func contact(p,foe):
	if p.act not in MOVES or p.spent:return {}
	var m=MOVES[p.act]
	if p.t<m[0] or p.t>=m[0]+m[1]:return {}
	var dx=(foe.x-p.x)*p.face
	if dx<=0 or dx>m[3]:return {}
	if foe.y-p.y>40 and p.act!="ARC":return {}
	if foe.y-p.y>81 or p.y-foe.y>63:return {}
	var result="HIT"
	var loss=m[4]
	var wear=0
	if foe.act=="COVER" and foe.face==-p.face:
		if foe.perfect and foe.t<OPEN:
			result="CATCH"
			loss=0
		else:
			wear=mini(m[5],foe.ribs)
			if wear==foe.ribs:result="BREAK"
			else:
				result="COVER"
				loss=0
	return {"src":p.id,"move":p.act,"kind":result,"wear":wear,"hit":mini(foe.hp,loss),
		"x":foe.x-17*p.face,"y":foe.y+48,"dir":p.face,"at":age,"face_age":foe.t,"impact":p.t}

func register(e):
	var p=team[e.src]
	var foe=team[1-e.src]
	var m=MOVES[e.move]
	p.spent=true
	# The event is expressed in bridge space. Both silhouettes share one contact point.
	var spacing=absi(p.x-foe.x)
	var guarded=e.kind!="HIT"
	var nose=mini(49,roundi(spacing*.47)) if guarded else 12
	var px=foe.x-nose*e.dir
	var height=foe.y+51 if guarded else clampi(p.y+54,foe.y+(15 if foe.y>p.y+42 else 26),foe.y+72)
	e["world_x"]=px
	e["world_y"]=height
	e["stamp"]=live
	p.touch={"k":live,"act":e.move,"kind":e.kind,"age":p.t,"x":px,"y":height}
	foe.brace={"k":live,"kind":e.kind,"reach":nose,"x":px,"y":height}
	e["before"]=foe.hp
	e["shield"]=foe.ribs
	foe.ribs-=e.wear
	if e.kind=="CATCH":
		foe.dew=mini(DROP_LIMIT,foe.dew+1)
		foe.stats["catch"]+=1
		foe.perfect=false
		say(foe.id,"RAIN +1" if foe.dew<DROP_LIMIT else "FULL")
		set_act(p,"STAGGER",24)
		p.vx=-3*e.dir
		freeze=maxi(freeze,6)
	elif e.kind=="COVER":
		foe.regen=58
		foe.stats.cover+=1
		foe.vx=3*e.dir
		say(foe.id,"GUARD")
		freeze=maxi(freeze,3)
	else:
		foe.hp-=e.hit
		foe.regen=50
		p.stats.damage+=e.hit
		p.stats[e.move.to_lower()]+=1
		p.chain+=1
		p.chain_end=50
		p.stats.best=maxi(p.chain,p.stats.best)
		foe.chain=0
		foe.vx=m[7]*e.dir
		if e.kind=="BREAK":
			foe.regen=71
			p.stats["break"]+=1
			say(p.id,"SHATTER")
		else:say(p.id,("%d CHAIN"%p.chain) if p.chain>1 else ("%d DMG"%e.hit))
		set_act(foe,"HURT" if e.kind=="HIT" else "CRACK",m[6]+(11 if e.kind=="BREAK" else 0))
		freeze=maxi(freeze,m[8])
	e["after"]=foe.hp
	e["remaining"]=foe.ribs
	e["rain"]=foe.dew
	changes.append(e)
	report.append(e.duplicate(true))

func conclude():
	if team[0].hp==0 or team[1].hp==0:finish="K.O."
	elif clock<=0:finish="TIME"
	else:return
	var gap=team[0].hp-team[1].hp
	victor=0 if gap>0 else (1 if gap<0 else -1)
	for p in team:
		if p.hp==0:set_act(p,"DOWN",100)

func tick(a,b):
	changes=[]
	if finish!="":return
	age+=1
	if freeze>0:
		freeze-=1
		return
	for i in 2:pulse[i]=maxi(0,pulse[i]-1)
	live+=1
	clock-=1
	var old_shapes=[]
	for fighter in team:
		var prev={}
		for field in ["id","act","t","x","y","vy","face","lock","touch","brace","lift","delta","pace","perfect"]:
			prev[field]=fighter[field]
		prev["feet"]=fighter.feet.duplicate()
		old_shapes.append(prev)
	var before=[Vector2i(team[0].x,team[0].y),Vector2i(team[1].x,team[1].y)]
	var keys=[a,b]
	for i in 2:
		accept(team[i],team[1-i],keys[i],keys[i]&~last[i])
		last[i]=keys[i]
	for p in team:travel(p)
	separate()
	for p in team:
		advance_pose(p,before[p.id])
		var other=team[1-p.id]
		p["nearby"]={"dx":(other.x-p.x)*p.face,"height":other.y-p.y,"mode":other.act,"age":other.t}
	var pair=[contact(team[0],team[1]),contact(team[1],team[0])]
	for e in pair:
		if not e.is_empty():register(e)
	for p in team:
		var old=old_shapes[p.id]
		if old.act!=p.act or (old.act=="STAGGER" and p.t==1) or (old.act=="CRACK" and p.t==1):
			p["source_pose"]=old
			p["transition"]=live
		p.t+=1
	conclude()

# Three CPU profiles. No access to the current player key mask.
func rival():
	if freeze or finish!="":return ai_key
	var p=team[1]
	var human=team[0]
	if mode==2:
		ai_key=ARC if live%83==0 else 0
		if live%83>39 and absi(p.x-human.x)>115:ai_key=WEST if p.x>human.x else EAST
		return ai_key
	if mode==3:return FAN
	var d=absi(human.x-p.x)
	var toward=WEST if human.x<p.x else EAST
	var away=3-toward
	if locked(p) or p.act in MOVES:
		ai_key=0
		return 0
	if defend>0:
		defend-=1
		ai_key=FAN
		return FAN
	var eta=delay(human)
	if (eta>=1 and eta<=4 and mode==1 and (plan+round_no)%4==1 and d<142 and p.cool==0):
		defend=5
		ai_key=FAN
		plan+=1
	elif live<cpu_due:ai_key=0
	elif d>136:
		ai_key=toward if (live%4!=0 or mode) else 0
	elif d>85 and plan%5 in [2,4]:ai_key=toward
	else:
		var seq=[ARC,TIP,FAN,ARC,TIP] if mode==0 else [ARC,TIP,TIP,FAN,ARC,HOP,TIP]
		ai_key=seq[plan%seq.size()]
		if affordable(p):ai_key=FLOOD
		if ai_key==ARC and p.y>0:ai_key=TIP
		if ai_key==FAN:defend=13 if mode==0 else 9
		if ai_key==HOP:ai_key|=toward
		plan+=1
		cpu_due=live+(55 if mode==0 else 43) if ai_key==ARC else live+(33 if mode==0 else 24)
	return ai_key


# Pose-only state. The referee never reads it. X is a planted world coordinate,
# Y is the sole lift. Walking is parameterised by measured distance after collision.
func advance_pose(p,old):
	var dx=(p.x-old.x)*p.face
	p.delta=dx
	p.lift=maxi(0,p.lift-1)
	p.splash=maxi(0,p.splash-1)
	if p.y:
		p.pace=0
		p.step=false
		var flex=clampf(p.y/56.,0.,1.)
		var glide=clampf((14.-p.vy)/28.,0.,1.)
		p.feet[0]=Vector2(p.x-p.face*(16+4*flex),flex*(9+6*glide))
		p.feet[1]=Vector2(p.x+p.face*(16-12*flex),flex*(21-12*glide))
		return
	if old.y:
		p.lift=8
		p.splash=9
		p.feet=[Vector2(p.x-p.face*16,0),Vector2(p.x+p.face*16,0)]
	if p.act=="WALK" and dx!=0:
		if not p.step:
			p.pace=0
			if (p.feet[0].x-p.feet[1].x)*p.face>0:
				p.feet.reverse()
		p.step=true
		p.pace=posmod(p.pace+dx,64)
		p.trot=6
		for j in 2:
			var u=posmod(p.pace+j*32,64)
			var point=16.-(u-32.) if u>=32 else -16.+64.*smoothstep(0.,32.,float(u))-u
			var up=0. if u>=32 else 12.*pow(sin(PI*u/32.),1.28)
			p.feet[j]=Vector2(p.x+p.face*roundi(point),roundi(up))
		if p.pace%32==0:p.splash=4
		return
	p.step=false
	# Bring the free foot down first. Pin the support foot for the complete transfer.
	if p.trot>0:
		var forward=1 if p.feet[1].x*p.face>=p.feet[0].x*p.face else 0
		var air=0 if p.feet[0].y>p.feet[1].y else 1
		if p.trot==6:p["settle"]=air
		var j=p.settle if p.trot>=4 else 1-p.settle
		var n=1+posmod(p.trot-1,3)
		var goal=p.x+(16 if forward==j else -16)*p.face
		p.feet[j]=Vector2(lerpf(p.feet[j].x,goal,1./n),0 if n==1 else maxf(3.,p.feet[j].y*.64))
		p.trot-=1
		if p.trot==0 and forward==0:p.feet.reverse()
		return
	if (p.feet[0].x-p.feet[1].x)*p.face>0:p.feet.reverse()
	if p.act in ["ARC","FLOOD"] and not old.y:
		var big=p.act=="FLOOD"
		var a=5 if big else 14
		var shift=32 if big else 8
		var u=clampf((p.t-a+1)*.25,0.,1.)
		var reset=smoothstep(a+4.,a+12.,float(p.t))
		var pre=smoothstep(0.,a-1.,float(p.t)) if big else 0.
		var shift_back=(1.-reset)*(pre*14.-shift*u)
		var shift_front=(smoothstep(0.,1.,u)-u)*shift+6*minf(sin(PI*u),1.)
		p.feet[0]=Vector2(p.x+roundi(-16+shift_back)*p.face,roundi(4*sin(PI*pre)+9*sin(PI*reset)))
		p.feet[1]=Vector2(p.x+roundi(16+shift_front)*p.face,roundi((11 if big else 7)*sin(PI*u)))
		if p.t==a+3:p.splash=6
		return
	if dx!=0:p.splash=maxi(3,p.splash)
	for j in 2:
		var target=p.x+(16 if j else -16)*p.face
		var start=p.feet[j]
		var d=absf(target-start.x)
		p.feet[j]=Vector2(move_toward(start.x,target,absi(dx)+5),move_toward(start.y,0.,3.) if d<6 else 3)
