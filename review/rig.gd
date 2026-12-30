extends SceneTree
const Display=preload("res://lantern.gd")
const Flow=preload("res://flow.gd")
const Combat=preload("res://clash.gd")
var paint=Display.new()
var game=Flow.new()
var out
var rows=PackedStringArray(["shot,frame,live,action,actor,x,y,foot1,height1,foot2,height2,shoulderX,shoulderY,elbowX,elbowY,gripX,gripY,tipX,tipY,hitX,hitY,armErr,legErr,lowest,top,contact"])
var arm_error=0.
var leg_error=0.
var held=0
var drift=0.
var last_pose={}
var stance=0
var hit_error=0.
var overrun=0.
var hits=0
var freeze_ok=true
func metrics(d,label):
	for p in d.team:
		var q=paint.pose(p,d.live)
		var hip=q.hip
		var arm=0.
		var leg=0.
		for j in q.arms:
			arm=maxf(arm,maxf(absf(j[0].distance_to(j[1])-20),absf(j[1].distance_to(j[2])-19)))
		for j in q.legs:
			leg=maxf(leg,maxf(absf(j[0].distance_to(j[1])-24),absf(j[1].distance_to(j[2])-22)))
		arm_error=maxf(arm,arm_error)
		leg_error=maxf(leg,leg_error)
		var contact=""
		var finger=q.hand
		var tip=q.tip
		if p.get("nearby",{}).get("mode","")=="COVER" and p.nearby.dx>0 and absf(p.nearby.height)<58. and not q.flash and q.mode!="COVER":
			var clearance=p.nearby.dx-minf(49.,roundf(p.nearby.dx*.47))-tip.x
			overrun=maxf(overrun,-clearance)
		var peak=minf(271-p.y+q.head.y-22,271-p.y+q.tip.y)
		var lower=maxf(q.feet[0].y,q.feet[1].y)
		for e in d.report:
			if e.at!=d.age:continue
			contact=e.kind
			if p.id==e.src:
				var point=Vector2(p.x+q.hit.x*p.face,p.y-q.hit.y)
				hit_error=maxf(hit_error,point.distance_to(Vector2(e.world_x,e.world_y)))
				hits+=1
			elif e.kind!="HIT":
				var point=Vector2(p.x+q.tip.x*p.face,p.y-q.tip.y)
				hit_error=maxf(hit_error,point.distance_to(Vector2(e.world_x,e.world_y)))
		var key=label+str(p.id)
		if last_pose.has(key):
			var prev=last_pose[key]
			if prev[0]==d.live:
				if prev[1]!=q:freeze_ok=false
				held+=1
			if label=="GAIT" and p.act=="WALK" and prev[1].mode=="WALK":
				for m in 2:
					if q.feet[m].y==0 and prev[1].feet[m].y==0:
						var now=p.x+q.feet[m].x*p.face
						var before=prev[2]+prev[1].feet[m].x*p.face
						drift=maxf(drift,absf(now-before))
						stance+=1
		last_pose[key]=[d.live,q,p.x]
		var row=[label,d.age,d.live,p.act,p.id,p.x,p.y,p.x+q.feet[0].x*p.face,-q.feet[0].y,p.x+q.feet[1].x*p.face,-q.feet[1].y,q.arms[1][0].x,q.arms[1][0].y,q.arms[1][1].x,q.arms[1][1].y,finger.x,finger.y,tip.x,tip.y,q.hit.x,q.hit.y,arm,leg,lower,peak,contact]
		rows.append(",".join(PackedStringArray(row)))
func _init():
	var args=OS.get_cmdline_user_args()
	out=args[0] if args.size()>0 else ""
	if out!="" and not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(out)):
		push_error("Choose an existing writable directory for bones.csv")
		quit(2)
		return
	for preset in [[false,0,"L14"],[false,1,"L15"],[false,2,"L20"],[true,0,"W01"],[true,1,"W02"]]:
		game.begin_study(preset[0])
		game.sample(preset[1])
		for n in range(44):
			game.inspect_frame(n-game.cursor)
			metrics(game.d,preset[2])
	game.choose(0)
	game.begin()
	game.phase="BOUT"
	game.d=Combat.new(0,1,338)
	for j in range(89):
		var key=Combat.EAST if j<32 else Combat.WEST if j<64 else (Combat.HOP|Combat.EAST if j==64 else Combat.EAST)
		game.held=key
		game.d.tick(key,0)
		metrics(game.d,"GAIT")
	for j in 12:
		game.d.tick(0,0)
		metrics(game.d,"GAIT")
	for row in [[2,"RAIN"],[3,"BREAK"],[0,"SHOWER"],[1,"SQUALL"]]:
		game.choose(row[0])
		game.begin("TOUR")
		for j in 1250:
			var phase=game.phase
			game.tick(0)
			if phase=="BOUT":
				metrics(game.d,row[1]+str(game.round_no))
			if game.phase in ["MARK","RESULT"]:
				break
	if out!="":
		var stream=FileAccess.open(out.path_join("bones.csv"),FileAccess.WRITE)
		if stream==null:
			quit(2)
			return
		stream.store_string("\n".join(rows)+"\n")
		stream.close()
	var data={"samples":rows.size()-1,"held":held,"freezeOk":freeze_ok,"planted":stance,"drift":drift,"hits":hits,"reachError":hit_error,"overrun":overrun,"upper":arm_error,"lower":leg_error}
	var ok=rows.size()==4031 and held==400 and freeze_ok and stance==63 and drift<.001 and hits==45 and hit_error<.001 and overrun<.001 and maxf(arm_error,leg_error)<.001
	print(("PASS" if ok else "FAIL")+" | JOINTS "+JSON.stringify(data))
	quit(0 if ok else 1)
