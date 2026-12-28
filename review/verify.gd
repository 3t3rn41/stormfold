extends SceneTree
const Stage=preload("res://stage.gd")
const Duel=preload("res://clash.gd")
const Kit=preload("res://starter/look.gd")
const Flow=preload("res://flow.gd")
var stage
var game
var out
var count=0
var photos=0
var lines=PackedStringArray()
var cases={}
var faults=0
var result_pages={}
func _init():
	go.call_deferred()
func check(ok,label):
	if not ok:
		faults+=1
		push_error("FAILED / "+label)
	count+=1
func save_photo(name,frame=null):
	if frame==null:frame=stage.capture()
	check(frame.get_width()==640 and frame.get_height()==360,"viewport "+name)
	check(frame.save_png(out.path_join(name+".png"))==OK,"write "+name)
	photos+=1
func send(code,down):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=down
	stage._input(ev)
func press(code):
	send(code,true)
	send(code,false)
func point(at,down,x,y):
	var ev=InputEventScreenTouch.new()
	ev.index=at
	ev.position=Vector2(x,y)*2
	ev.pressed=down
	stage._input(ev)
func touch(x,y):
	point(0,true,x,y)
	point(0,false,x,y)
func mouse(x,y):
	var ev=InputEventMouseButton.new()
	ev.position=Vector2(x,y)*2
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	stage._input(ev)
	ev.pressed=false
	stage._input(ev)
func ready():
	for i in 95:
		if game.phase!="READY":break
		stage.push_tick()
	check(game.phase=="BOUT" and game.d.age==0,"ready gate")
func event_text(d):
	var tags=PackedStringArray()
	for e in d.changes:tags.append("%d-%s-%s-%d-%d"%[e.src,e.move,e.kind,e.hit,e.wear])
	return "NONE" if tags.is_empty() else "+".join(tags)
func log_row(tag,d,a,b):
	var cols=[tag,d.mode,d.round_no,d.age,a,b,d.live,d.clock,d.freeze]
	for p in d.team:cols.append_array([p.x,p.y,p.hp,p.ribs,p.dew,p.act,p.t])
	cols.append_array([event_text(d),d.victor,d.finish if d.finish!="" else "PLAY"])
	var strings=PackedStringArray()
	for k in cols:strings.append(str(k))
	lines.append(",".join(strings))
	cases[tag]=cases.get(tag,0)+1

func starter():
	var kit=Kit.new()
	root.add_child(kit)
	kit.set_physics_process(false)
	for j in 8:
		var ev=InputEventKey.new()
		ev.pressed=true
		ev.keycode=KEY_1+j
		kit._input(ev)
		kit.age=18
		check(kit.pose(1,18).act==kit.PHASES[j],"starter pose "+str(j+1))
		var plate=kit.plate()
		if j==4:save_photo("01-material",plate)
		check(plate.get_pixel(40,350).a>.99,"starter opaque")
	kit.free()
	save_photo("02-dock")
	press(KEY_H)
	check(game.phase=="GUIDE","manual")
	save_photo("03-controls")
	touch(236,310)
	check(game.phase=="PORT","leave manual")
	press(KEY_Z)
	check(game.phase=="PORT" and game.saved.is_empty(),"empty film")
	stage.ghost_note=0
	press(KEY_M)
	check(stage.voice.muted,"effect mute")
	press(KEY_M)
	for kind in ["ARC","TIP","FLOOD","HIT","CATCH","COVER","BREAK","HOP","GO"]:
		var snd=stage.voice.grain(kind)
		check(snd.format==AudioStreamWAV.FORMAT_16_BITS and snd.data.size()>100 and snd.get_length()>.03,"noise "+kind)

func frames():
	mouse(366,331)
	check(game.phase=="STUDY" and game.cursor==19,"open study")
	var expected=[["COVER",100,15,0],["CATCH",100,36,1],["HIT",78,36,0]]
	for i in 3:
		press(KEY_1+i)
		var a=game.d.team[0]
		check([game.d.report[0].kind,a.hp,a.ribs,a.dew]==expected[i],"frame bracket "+str(i))
		check(game.offset+1==[14,15,20][i],"open display")
		save_photo(["04-early","05-catch","06-late"][i])
		press(KEY_LEFT)
		check(game.cursor==18 and game.d.report.is_empty(),"before contact")
		press(KEY_RIGHT)
		check(game.cursor==19 and game.d.report[0].at==19,"contact frame")
	touch(166,337)
	press(KEY_A)
	check(game.offset==13 and game.d.team[0].ribs==15,"one step earlier")
	press(KEY_D)
	check(game.offset==14 and game.d.team[0].dew==1,"one step later")
	touch(56+9*24,291)
	check(game.cursor==24,"touch timebar")
	for j in 70:press(KEY_RIGHT)
	check(game.cursor==43,"upper scrub")
	for j in 50:press(KEY_LEFT)
	check(game.cursor==0,"lower scrub")
	for offset in range(10,23):
		var sim=Duel.new(2,1,112)
		for ix in range(1,44):
			var human=Duel.FAN if ix>offset else 0
			var ai=sim.rival()
			sim.tick(human,ai)
			log_row("L%02d"%(offset+1),sim,human,ai)
			check(sim.team==game.timeline[offset-10][ix].team,"frame snapshot")
		var event=sim.report[0]
		check(event.at==19 and event.kind==("COVER" if offset<14 else ("CATCH" if offset<=18 else "HIT")),"sweep")
	touch(102,102)
	check(game.high and game.cursor==22,"swap timing action")
	for j in 3:
		press(KEY_1+j)
		check(game.d.team[0].hp==[78,100,78][j],"jump life")
		if j!=1:check(game.d.report[0].at==[22,0,19][j],"jump impact")
		save_photo(["21-fall","22-clear","23-rise"][j])
	for start in range(1,14):
		var sim=Duel.new(2,1,112)
		for ix in range(1,44):
			var human=Duel.HOP if ix==start else 0
			var ai=sim.rival()
			sim.tick(human,ai)
			log_row("W%02d"%start,sim,human,ai)
			check(sim.team==game.timeline[start-1][ix].team,"height sweep")
		check(sim.report.is_empty()==(start>1 and start<13),"jump result")
	press(KEY_W)
	check(not game.high and game.cursor==19,"return to guard")
	press(KEY_Q)

func inputs():
	touch(27,285)
	touch(91,334)
	ready()
	point(2,true,101,334)
	point(3,true,174,334)
	stage.push_tick()
	check(game.d.team[0].x==215 and game.d.team[0].y==14,"two fingers")
	point(3,false,174,334)
	stage.push_tick()
	check(stage.held()==2,"one finger remains")
	var drag=InputEventScreenDrag.new()
	drag.index=2
	drag.position=Vector2(58,654)
	stage._input(drag)
	check(stage.held()==1,"slide directions")
	point(2,false,30,332)
	for j in 8:stage.push_tick()
	press(KEY_J)
	stage.push_tick()
	check(game.d.team[0].act=="TIP" and game.d.team[0].y>0,"air tip")
	save_photo("07-jump")
	press(KEY_P)
	var before=game.ending().duplicate(true)
	for j in 120:stage.push_tick()
	check(before==game.ending() and game.phase=="BREAK","pause clocks")
	save_photo("08-pause")
	touch(192,204)
	send(KEY_D,true)
	stage._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.phase=="BREAK" and stage.held()==0 and stage.latched==0,"focus release")
	press(KEY_R)
	ready()
	send(KEY_A,true)
	send(KEY_LEFT,true)
	send(KEY_A,false)
	check(stage.held()==1,"two physical aliases")
	for j in 80:stage.push_tick()
	send(KEY_LEFT,false)
	check(game.d.team[0].x==46,"west clamp")
	press(KEY_Q)
	press(KEY_3)
	press(KEY_ENTER)
	ready()
	# Countdown does not consume input tape. Each lesson tick uses three physics callbacks.
	while game.d.age<14:stage.push_tick()
	send(KEY_L,true)
	while game.d.age<19:stage.push_tick()
	send(KEY_L,false)
	check(game.d.report[0].kind=="CATCH" and game.d.team[0].dew==1,"manual catch")
	check(game.rate==3 and game.tape.size()==19,"lesson slow time")
	press(KEY_I)
	while game.d.age<27:stage.push_tick()
	check(game.d.team[0].dew==1 and game.d.team[0].act!="FLOOD","one drop locked")
	press(KEY_Q)

func recovery():
	for case in [["HIT",50,18],["COVER",58,36],["BREAK",71,20]]:
		var d=Duel.new(0,1,112)
		var defender=d.team[0]
		defender.ribs=case[2]
		defender.regen=100
		for j in 19:d.tick(0 if case[0]=="HIT" else Duel.FAN,Duel.ARC if j==0 else 0)
		check(d.report[0].kind==case[0] and defender.regen==case[1],"delay "+case[0])
		var left=defender.ribs
		while d.freeze>0:d.tick(0,0)
		for j in case[1]:
			d.tick(0,0)
			check(defender.ribs==left,"shield delay "+case[0])
		d.tick(0,0)
		check(defender.ribs==left+1,"shield return "+case[0])
		for j in 50:d.tick(0,0)
		check(defender.ribs==36,"shield max "+case[0])

func exercises():
	recovery()
	# Synthetic probes are separate from the input only round records.
	var d=Duel.new(0,1,92)
	for t in 60:d.tick(Duel.TIP,0)
	check(d.team[1].hp==91 and d.report.size()==1,"single contact on hold")
	d=Duel.new(0,1,214)
	for t in 23:d.tick(Duel.TIP if t==0 else 0,0)
	check(d.report.is_empty() and d.team[1].hp==100,"tip range")
	d=Duel.new(0,1,112)
	for t in 33:d.tick(Duel.HOP if t==1 else 0,Duel.ARC if t==0 else 0)
	check(d.team[0].y==0 and d.team[0].hp==100 and d.report.is_empty(),"clear sweep")
	d=Duel.new(0,1,70)
	for t in 36:d.tick(Duel.EAST|(Duel.HOP if t==0 else 0),0)
	check(d.team[0].x>d.team[1].x and d.team[0].face==-1,"jump turnaround")
	d=Duel.new(0,1,92)
	for t in 7:d.tick(Duel.TIP if t==0 else 0,Duel.TIP if t==0 else 0)
	check(d.team[0].hp==91 and d.team[1].hp==91 and d.report.size()==2,"symmetric clash")
	var stopped=d.live
	for t in 3:
		d.tick(Duel.ARC,Duel.ARC)
		check(d.live==stopped and d.freeze==2-t,"hit stop")
	d.tick(0,0)
	check(d.live==stopped+1,"hit stop expiry")
	d=Duel.new(0,1,110)
	for t in 19:d.tick(Duel.FAN if t==0 or t>=17 else 0,Duel.ARC if t==0 else 0)
	check(d.report[0].kind=="COVER" and d.team[0].dew==0,"reopen cooldown")
	d=Duel.new(0,1,112)
	d.team[0].dew=3
	for t in 19:d.tick(32 if t>=14 else 0,16 if t==0 else 0)
	check(d.team[0].dew==3,"rain ceiling")
	d=Duel.new(0,1,216)
	for t in 2700:d.tick(0,0)
	check(d.victor==-1 and d.finish=="TIME" and d.clock==0,"draw at zero")
	d=Duel.new(0,1,92)
	for t in 2800:d.tick(Duel.TIP if t==0 else 0,0)
	check(d.victor==0 and d.finish=="TIME" and d.live==2700 and d.age==2703,"time by HP")
	var tie=Flow.new()
	tie.begin()
	# A separate inert duel provides a real tie for the match wrapper.
	tie.d=Duel.new()
	for t in 2700:tie.d.tick(0,0)
	tie.score=[1,1]
	tie.phase="BOUT"
	tie.stop()
	check(tie.phase=="BETWEEN" and tie.score==[1,1],"draw preserves score")
	tie.next()
	check(tie.score==[1,1] and tie.d.clock==2700 and tie.d.team[1].hp==100,"fresh tie round")

func run_set(tier,watch,tag):
	press(KEY_Q)
	press(KEY_1+tier)
	press(KEY_V if watch else KEY_ENTER)
	check(game.selected==tier and game.phase=="READY","select "+tag)
	var n=0
	var hits=0
	var rounds=0
	var exchanges=0
	var tag_end=[]
	for j in 15000:
		if game.phase in ["RESULT","MARK"]:break
		if game.phase=="BETWEEN" and game.source=="HANDS":press(KEY_ENTER)
		var old=game.d.age
		var was=game.phase
		stage.push_tick()
		var d=game.d
		if j==14 and tag=="A":save_photo("09-ready")
		if was!="BOUT" or d.age==old:continue
		var current=game.tape.back()
		var key=tag+str(game.round_no)
		log_row(key,d,current[0],current[1])
		n+=1
		check(d.team[0].hp>=0 and d.team[1].hp>=0 and d.team[0].x>=46 and d.team[1].x<=594,"valid state")
		check(d.clock+d.live==2700,"active clock")
		check(d.team[0].stats.damage+d.team[1].hp==100 and d.team[1].stats.damage+d.team[0].hp==100,"damage balance")
		if tag=="C" and d.age==14:save_photo("10-alert")
		if tag=="C" and d.age==118:save_photo("11-surge")
		if key=="B1" and d.age==141:save_photo("12-squall")
		for e in d.changes:
			exchanges+=1
			if e.kind=="CATCH":hits+=1
		if game.phase!="BOUT":
			rounds+=1
			tag_end.append(game.ending())
			if game.phase=="BETWEEN" and key=="A1":save_photo("13-round")
	if tier<2:
		check(game.phase=="RESULT" and game.score==([2,0] if watch else [0,2]) and rounds==2,"two wins "+tag)
		if watch:check(hits>=2,"tour catch "+tag)
	else:
		check(game.phase=="MARK" and rounds==1,"lesson exit")
		var hero=game.d.team[0]
		check((tier==2 and hero.stats["catch"]==2 and hero.stats.flood==1 and hero.dew==0 and game.banner=="RAIN MASTER") or (tier==3 and hero.stats["break"]==1 and game.banner=="RIBS BROKEN"),"drill score")
	save_photo({"A":"14-win","B":"15-hard","C":"16-rain","D":"17-break","E":"18-loss"}[tag])
	var found=game.ending()
	var recorded=game.tape.duplicate(true)
	print("CHECK ",tag," ticks ",n," contacts ",exchanges," endings ",tag_end)
	press(KEY_Z)
	ready()
	for j in 3400:
		stage.push_tick()
		if game.phase=="ECHO":break
	check(game.phase=="ECHO" and game.ending()==found and recorded==game.tape,"tape replay "+tag)
	if tag=="A":save_photo("19-replay")
	press(KEY_Z)
	ready()
	for j in 8:stage.push_tick()
	press(KEY_X)
	check(game.source=="HANDS" and game.switched==8 and game.tape==recorded.slice(0,8),"takeover position")
	send(KEY_A,true)
	for j in 12:stage.push_tick()
	send(KEY_A,false)
	check(game.tape[-1][0]==1 and game.saved.tape==recorded,"fork retained original")
	if tag=="B":save_photo("20-branch")
	press(KEY_Q)

func go():
	out=OS.get_cmdline_user_args()[0]
	lines.append("run,tier,round,frame,a,b,live,clock,freeze,ax,ay,ah,ar,ad,act_a,age_a,bx,by,bh,br,bd,act_b,age_b,event,victor,end")
	stage=Stage.new()
	root.add_child(stage)
	stage.set_physics_process(false)
	game=stage.s
	starter()
	frames()
	inputs()
	exercises()
	for j in 4:run_set(j,true,["A","B","C","D"][j])
	run_set(0,false,"E")
	check(cases.size()==34,"34 streams")
	check(photos==23,"23 key views")
	var output=FileAccess.open(out.path_join("replay.csv"),FileAccess.WRITE)
	output.store_string("\n".join(lines)+"\n")
	output.close()
	print("CHECK response counts ",cases)
	print("CHECK checks ",count," failures ",faults)
	if faults:
		quit(1)
		return
	print("RESULT PASS | STORMFOLD | ",lines.size()-1," ticks | ",photos," plates | ",cases.size()," input streams")
	quit()
