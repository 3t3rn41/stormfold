extends RefCounted
const Duel=preload("res://clash.gd")
const NAMES=["SHOWER","SQUALL","LESSON","SHELL"]
const SKILL=["SLOW APPROACH","QUICK COUNTERS","CATCH TWO ARCS","BREAK THE GUARD"]
var phase="PORT"
var source="HANDS"
var previous=""
var d
var selected=0
var round_no=1
var score=[0,0]
var held=0
var total=0
var timer=0
var rate=1
var tape=[]
var saved={}
var playback=[]
var replay_rank={}
var timeline=[]
var offset=14
var cursor=19
var banner=""
var high=false
var switched=-1
var agent_guard=0

func _init():
	port()

func port():
	phase="PORT"
	source="HANDS"
	timeline.clear()
	d=Duel.new(selected,1,308)
	held=0
	total=0
	timer=0
	score=[0,0]
	round_no=1
	rate=1
	switched=-1
	banner=""

func choose(k):
	selected=posmod(k,4)
	port()

func begin(kind="HANDS"):
	if kind=="TAPE":
		if saved.is_empty():return
		selected=saved.tier
		round_no=saved.round_no
		score=saved.score.duplicate()
		playback=saved.tape.duplicate(true)
		replay_rank=saved.ending
	else:
		score=[0,0]
		round_no=1
		playback=[]
	source=kind
	fresh()

func fresh():
	phase="READY"
	timer=58
	if selected>=2:timer=36
	rate=3 if selected==2 and source=="HANDS" else 1
	total=0
	held=0
	tape=[]
	switched=-1
	agent_guard=0
	d=Duel.new(selected,round_no,112 if selected>=2 else 216)
	banner=""

func guide():
	if phase=="PORT":phase="GUIDE"
	elif phase=="GUIDE":port()

func hold():
	if phase=="BREAK":
		phase=previous
	elif phase in ["BOUT","READY"]:
		previous=phase
		phase="BREAK"
		held=0

func takeover():
	if phase in ["READY","BOUT"] and source!="HANDS":
		switched=d.age
		source="HANDS"
		held=0
		if selected==2:rate=3

func begin_study(jumping=false):
	high=jumping
	phase="STUDY"
	timeline=[]
	for start in (range(13) if high else range(10,23)):
		var frames=[]
		var scene=Duel.new(2,1,112)
		frames.append(snapshot(scene))
		for i in range(1,44):
			var bit=(Duel.HOP if i==start+1 else 0) if high else (Duel.FAN if i>start else 0)
			scene.tick(bit,scene.rival())
			frames.append(snapshot(scene))
		timeline.append(frames)
	offset=1 if high else 14
	cursor=22 if high else 19
	inspect_frame(0)

func snapshot(scene):
	return {"team":scene.team.duplicate(true),"clock":scene.clock,"age":scene.age,"freeze":scene.freeze,"last":scene.last.duplicate(),
		"label":scene.label.duplicate(),"pulse":scene.pulse.duplicate(),"report":scene.report.duplicate(true),"live":scene.live}

func inspect_frame(delta):
	cursor=clampi(cursor+delta,0,43)
	d=timeline[offset if high else offset-10][cursor]

func adjust(shift):
	offset=clampi(offset+shift,0,12) if high else clampi(offset+shift,10,22)
	inspect_frame(0)

func sample(n):
	offset=([0,1,12] if high else [13,14,19])[n]
	cursor=22 if high else 19
	inspect_frame(0)

func guide_key():
	var a=d.team[0]
	var b=d.team[1]
	var gap=absi(a.x-b.x)
	var walk=Duel.EAST if b.x>a.x else Duel.WEST
	if d.freeze:return held
	if d.locked(a) or a.act in Duel.MOVES:return 0
	if agent_guard>0:
		agent_guard-=1
		return Duel.FAN
	var arrival=d.delay(b)
	if b.act in Duel.MOVES and arrival in [1,2,3] and gap<=Duel.MOVES[b.act][3]+8 and a.cool<2:
		agent_guard=3
		return Duel.FAN
	if a.dew>=2 and gap<179:return Duel.FLOOD
	if selected==2:
		if gap>131:return walk
		return 0
	if selected==3:
		if gap>130:return walk
		return Duel.ARC if (d.last[0]&Duel.ARC)==0 else 0
	if b.act=="STAGGER" and a.dew<2 and gap<=96:return Duel.TIP
	if gap>122:return walk
	if b.act in Duel.MOVES and arrival>=0:return 0
	if a.dew==1 and not d.locked(b):return 0
	if gap>87 and d.live%3!=1:return walk
	if (d.last[0]&Duel.ARC)==0 and gap>92:return Duel.ARC
	if d.last[0]&Duel.TIP:return 0
	return Duel.TIP

func stop():
	if source=="TAPE":
		phase="ECHO"
		banner="FILM END"
		assert(replay_rank==ending() and tape==playback)
		return
	saved={"tier":selected,"round_no":round_no,"score":score.duplicate(),"tape":tape.duplicate(true),"ending":ending()}
	if selected>=2:
		phase="MARK"
		if selected==2:
			banner="RAIN MASTER" if d.team[0].stats.flood>0 else "TRY A CATCH"
		else:
			banner="RIBS BROKEN" if d.team[0].stats["break"]>0 else "TRY TWO ARCS"
		return
	if d.victor>=0:score[d.victor]+=1
	phase="RESULT" if score.has(2) else "BETWEEN"
	if phase=="RESULT":banner="BRIDGE HELD" if score[0]==2 else "BRIDGE LOST"
	else:banner=["ROUND WON","ROUND LOST","DRAW"][d.victor if d.victor>=0 else 2]
	timer=92

func ending():
	return [d.age,d.clock,d.victor,d.finish,d.team[0].hp,d.team[1].hp,d.report.size(),d.team[0].stats.duplicate(true)]

func next():
	if phase=="BETWEEN":
		round_no+=1
		fresh()

func tick(mask):
	if phase=="BREAK" or phase=="STUDY":return false
	total+=1
	if phase=="READY":
		timer-=1
		if timer<=0:phase="BOUT"
		return false
	if phase=="BETWEEN" and source=="TOUR":
		timer-=1
		if timer<=0:next()
		return false
	if phase!="BOUT" or total%rate!=0:return false
	var other=d.rival()
	if source=="TAPE":
		assert(d.age<playback.size())
		mask=playback[d.age][0]
		assert(playback[d.age][1]==other)
	elif source=="TOUR":
		mask=guide_key()
	held=mask
	var used=d.freeze==0
	tape.append([mask,other])
	d.tick(mask,other)
	if d.finish!="" or (selected==2 and d.team[0].stats.flood>0) or (selected==3 and d.team[0].stats["break"]>0):stop()
	return used
