extends "res://starter/roof.gd"
# Pixel cutwork in a local, right-facing frame. All lengths are logical pixels.
var fpos=Vector2.ZERO
var facing=1
var coat=JADE
var glow=AQUA
var hem=OCEAN
var cloth=PINE
var crest=YOLK
var reverse=false
var blink=false
var ear_flex=0
var pose_art={}
const FROST=Color("c5d5de")
const SILT=Color("7d829e")
const PLUM=Color("412340")
const COPPER=Color("a05c49")
const CHALK=Color("ebe6da")
const INLAY=Color("ffe294")
const DUSK=Color("31365a")
const MOSS=Color("54677c")

func stripe(x,y,w,h,c):
	box(fpos.x+(x if facing>0 else -x-w+1),fpos.y+y,w,h,c)
func line(a,b,x,y,c,w=1):
	pen(fpos.x+facing*a,fpos.y+b,fpos.x+facing*x,fpos.y+y,c,int(w))
func bead(x,y,r,c):
	disk(fpos.x+facing*x,fpos.y+y,r,c)
func jewel(x,y,r,c):
	bit(fpos.x+facing*x,fpos.y+y,r,c)
func stroke(a,b,c,w=1):
	line(a.x,a.y,b.x,b.y,c,w)
func point(a,r,c):
	bead(a.x,a.y,r,c)
func colors(id):
	reverse=id==1
	coat=Color("c14055") if reverse else Color("118e91")
	glow=Color("ffa07b") if reverse else Color("70e1da")
	hem=Color("772444") if reverse else Color("155172")
	crest=Color("f3b971") if reverse else Color("ffdb91")
	cloth=Color("421f3d") if reverse else Color("19314e")
func shift(x,y):
	fpos+=Vector2(facing*roundi(x),roundi(y))

# HUD and stage use the same inlaid masks. The neck ends at the tied gorget.
func mask(x,y):
	var home=fpos
	shift(x,y)
	var fur=CHALK if blink else PAPER
	if reverse:
		for j in 4:
			var tail=Vector2(-25+3*j,-12+j*4+ear_flex)
			var root=Vector2(-3,-7)
			stroke(root,tail,NIGHT,4)
			stroke(root,tail,hem if j%2 else coat,2)
			stroke(root,tail+Vector2(2,-1),glow if j==0 else BERRY)
		bead(-1,0,12,NIGHT)
		bead(-1,0,11,cloth)
		for i in 6:
			line(-11+i,-5,-16+2*i,9+int(i*.65),NIGHT,3)
			line(-10+i,-6,-15+2*i,7+int(i*.65),SILT if i%2==0 else FROST,2)
		for i in 16:
			var start=-8+int(.38*i)
			var length=16-abs(i-5)/3
			stripe(start,-9+i,length,1,fur if i<8 else FROST)
		for j in 5:
			line(-9+j*2,-8,-7+j*2,-12-(3 if j==2 else 0),NIGHT,4)
			line(-9+j*2,-9,-6+j*2,-12-(2 if j==2 else 0),coat,2)
		line(-9,-10,3,-12,glow,2)
		line(-5,-12,1,-13,PEACH)
		for i in 16:
			var u=8+i
			var z=-2+int(i*.25)
			var v=maxi(1,7-int(.43*i))
			stripe(u,z,1,v,NIGHT)
			if i<13:stripe(u,z+1,1,maxi(1,v-2),crest if i<10 else COPPER)
		line(8,0,21,2,PAPER)
		line(10,2,19,3,COPPER)
		line(-10,-6,6,-3,NIGHT,4)
		line(-7,-6,4,-4,hem,2)
		line(2,-3,9,-4,NIGHT,3)
		line(3,-3,8,-4,glow)
		if not blink:stripe(5,-4,2,2,WHITE)
		line(-4,0,1,6,coat,2)
		line(-1,1,3,5,hem)
		jewel(-9,-2,3,PLUM)
		jewel(-9,-2,2,crest)
		line(-10,0,-12,9,crest)
		jewel(-12,10,2,PEACH)
	else:
		# Outer guard hairs flare back along the cheekbones.
		for j in [-1,1]:
			var a=-2+j*7
			var b=a+j*5+ear_flex
			line(a,-6,b,-18,NIGHT,6)
			line(a,-7,b,-18,FROST,4)
			line(a,-8,b,-15,hem,2)
			line(a,-9,b,-15,PINK)
			line(b-1,-17,b-2,-21,NIGHT,2)
			line(b,-16,b-1,-20,fur)
		bead(-1,-1,12,NIGHT)
		bead(-1,-2,11,SILT)
		bead(1,-3,10,fur)
		for j in 4:
			var end=Vector2(-15-j,1+3*j)
			var a=Vector2(-4,2*j-3)
			stroke(a,end+Vector2(-1,1),NIGHT,4)
			stroke(a,end,FROST if j>=2 else fur,3)
			line(-7,j*2-3,end.x-1,end.y-1,PAPER)
		line(-7,4,9,5,FROST,6)
		line(4,0,15,2,fur,6)
		line(4,5,13,4,Color("cca78e"),2)
		line(8,5,14,3,NIGHT)
		stripe(13,1,4,3,NIGHT)
		stripe(14,1,2,1,FROST)
		line(-9,-6,0,-2,coat,3)
		line(-7,-1,-2,1,BERRY,2)
		line(-2,-2,10,-3,NIGHT,4)
		line(0,-5,9,-5,FROST)
		if not blink:
			line(3,-2,8,-3,JADE,2)
			stripe(5,-3,2,2,INK)
			stripe(6,-3,1,1,WHITE)
		line(-11,-7,-1,-11,hem,3)
		line(-1,-11,8,-9,coat,3)
		line(-10,-9,-1,-12,glow)
		jewel(-2,-10,3,crest)
		jewel(-2,-10,1,coat)
		for i in 3:line(-7+i*3,3,-13+i*3,4+i,WHITE)
		jewel(-10,-3,2,crest)
		line(-11,-2,-12,6,crest)
		jewel(-12,7,1,WHITE)
	fpos=home

# Circle intersection for a projected hinge, with an explicit bend direction.
func hinge(a,b,U,V,sign_):
	var d=clampf(a.distance_to(b),absf(U-V)+.001,U+V-.001)
	var along=(U*U-V*V+d*d)/(2*d)
	var aim=a.direction_to(b)
	if aim==Vector2.ZERO:aim=Vector2.DOWN
	return a+aim*along+Vector2(aim.y,-aim.x)*sqrt(maxf(0.,U*U-along*along))*sign_

func raw_pose(p,k):
	var t=maxi(0,p.t-1)
	var mode=p.act
	var in_air=p.y>0
	var contact=p.get("touch",{})
	var guard_hit=p.get("brace",{})
	var age=k-contact.get("k",-100)
	var braced=k-guard_hit.get("k",-100)
	if age==0:
		mode=contact.act
		t=contact.age
	if braced==0 and guard_hit.kind=="BREAK":mode="COVER"
	var walking=mode=="WALK"
	var pace=p.get("pace",0)
	var a=TAU*pace/64.
	var beat=TAU*posmod(k,72)/72.+p.id*.75
	var bob=1.4*sin(beat)
	var weight=0.
	var lean=2.
	var sink=0.
	var load=0.
	var reach=0.
	var opening=0.
	var idle=-.89+.035*sin(beat+.42)
	var angle=idle
	var hurt=mode in ["HURT","CRACK","STAGGER"]
	var active=mode in ["ARC","TIP","FLOOD"]
	var wind=false
	var force=0.
	var drift=0.
	var back_sway=0.
	var bend=0.
	if walking:
		bob=1.9*cos(a*2.)
		drift=sin(a)*5
		weight=signi(p.get("delta",1))*2
		lean=weight*.56+1.
		back_sway=cos(a)*7.
		angle+=cos(a)*.098
	if in_air:
		lean=-1.5+clampf(p.get("vy",0)/4.,-3.,3.)
		angle=lerpf(idle,-.12,clampf(p.y/100.,0.,1.))
		bob=0.
	if p.get("lift",0)>0:
		var bounce=8-p.lift
		sink=7.*exp(-.3*bounce)*sin(.55*bounce+.83)
		lean+=sink*.69
	if active:
		var start={"TIP":6,"ARC":18,"FLOOD":10}[mode]
		var total={"TIP":20,"ARC":43,"FLOOD":36}[mode]
		var sustain={"TIP":8,"ARC":21,"FLOOD":14}[mode]
		wind=t<start
		load=smoothstep(-1.,start*.57,t)*(1.-smoothstep(start-5.,start,t))
		reach=smoothstep(start-(4 if mode=="TIP" else 6),start,t)*(1.-smoothstep(sustain,total-2,t))
		var follow=smoothstep(start,sustain+3.,t)*(1.-smoothstep(sustain+4.,total-1.,t))
		lean+=-8.*load+reach*(9. if mode=="TIP" else 12.)+follow*2
		weight=-4.*load+reach*5.
		sink+=4.*load+reach*4.+follow*3
		var chamber=-1.49 if mode=="ARC" else (-.24 if mode=="TIP" else -.05)
		angle=lerpf(idle,chamber,load)
		if mode=="ARC":
			var spool=smoothstep(-1.,9.,t)*(1.-smoothstep(13.,18.,t))
			angle=lerpf(idle,chamber,spool)
			bend=spool
		angle=lerpf(angle,-.11,reach)+follow*.29
		if mode=="FLOOD":
			opening=smoothstep(0,6,t)*(1.-smoothstep(16,28,t))
			force=smoothstep(3,10,t)*(1.-smoothstep(14,27,t))
		back_sway=-11*reach+7*load
	if mode=="COVER":
		opening=smoothstep(-1.,3.,t)
		if braced==0:opening=1.
		weight=-3.2*opening
		lean=lerpf(lean,-4.,opening)
		sink+=5.*opening
		angle=lerpf(idle,0.,opening)
	if hurt:
		var flinch=1.-smoothstep(3,maxi(7,p.get("lock",19)),t)
		lean-=flinch*13.
		weight=-4*flinch
		sink=flinch*8
		angle=lerpf(idle,.19,flinch)+sin(t*.38)*.11*flinch
		back_sway=-10*flinch
	var legs=[]
	for j in 2:
		var foot=Vector2(16 if j else -16,0)
		if p.has("feet"):
			var world=p.feet[j]
			foot=Vector2((world.x-p.x)*p.face,-world.y)
		elif walking:
			var u=posmod(pace+32*j,64)
			foot=Vector2(16.-(u-32.) if u>=32 else -16.+64.*smoothstep(0.,32.,u)-u,0 if u>=32 else -12.*sin(PI*u/32.))
		elif in_air:foot=Vector2(-21 if j==0 else 4,-14 if j==0 else -22)
		legs.append(foot)
	var hip=Vector2(weight,-42.+sink+bob+10.*smoothstep(45.,105.,p.y))
	for j in 2:
		var lateral=absf(legs[j].x-hip.x-(3 if j else -3))
		hip.y=maxf(hip.y,legs[j].y-5.-sqrt(maxf(0.,45.8*45.8-lateral*lateral)))
	var chest=hip+Vector2(lean,-sqrt(27.*27.-lean*lean))
	var head=chest+Vector2(2.+lean*.29,-13.+(2 if hurt else 0))
	var shoulder=chest+Vector2(6,3)
	var hand=shoulder+Vector2(20+drift,14+back_sway*.47)
	if active:
		hand+=Vector2(-14*load+15*reach,-18*bend+4.*load+2*reach)
	if mode=="COVER":hand=hand.lerp(Vector2(14,-51),opening)
	if hurt:hand=hand.lerp(shoulder+Vector2(13,28),clampf(sink*.12,0.,1.))
	var length=57.
	var flash=false
	var meet=Vector2.ZERO
	var held_attack=age>=0 and age<8 and active
	if held_attack:
		var hold=1.-smoothstep(0.,7.,age)
		meet=Vector2((contact.x-p.x)*p.face,p.y-contact.y)
		var x=clampf(meet.x-41.,10.,53.)
		var joint=Vector2(x,clampf(meet.y,-74.,-38.))
		hand=hand.lerp(joint,hold)
		flash=age==0
	if mode=="COVER" and braced>=0 and braced<7:
		var target=guard_hit.reach
		hand.x=lerpf(hand.x,clampf(target-35.,8.,14.),1.-smoothstep(0.,6.,braced))
	hand=shoulder+(hand-shoulder).limit_length(38.96)
	var rear_shoulder=chest+Vector2(-7,3)
	var rear_hand=rear_shoulder+Vector2(-13.+back_sway,21.+4.*load)
	if mode=="COVER" or mode=="FLOOD":rear_hand=rear_hand.lerp(hand+Vector2(-9.,3.),opening)
	rear_hand=rear_shoulder+(rear_hand-rear_shoulder).limit_length(38.98)
	if held_attack:
		var hold=1.-smoothstep(0.,7.,age)
		angle=lerp_angle(angle,(meet-hand).angle(),hold)
		length=lerpf(length,minf(59.,hand.distance_to(meet)),hold)
	if mode=="FLOOD" and flash:
		hand=shoulder+(Vector2(clampf(meet.x-27.,14.,49.),clampf(meet.y+3.,-56.,-42.))-shoulder).limit_length(38.96)
		angle=(meet-hand).angle()
	var span=lerpf(length,35.,opening)
	if mode=="COVER" and braced>=0 and braced<7:
		span=lerpf(span,guard_hit.reach-hand.x,1.-smoothstep(0.,6.,braced))
	if mode=="FLOOD" and flash:span=minf(span,hand.distance_to(meet))
	var tip=hand+Vector2.from_angle(angle)*span
	if mode=="COVER" and braced==0:
		tip=Vector2(guard_hit.reach,-51)
	var hit=meet if flash else tip
	var joints=[]
	for j in 2:
		var root=hip+Vector2(3 if j else -3,0)
		var ankle=legs[j]+Vector2(0,-5)
		joints.append([root,hinge(root,ankle,24.,22.,1.),ankle])
	var arms=[]
	for pair in [[rear_shoulder,rear_hand],[shoulder,hand]]:
		arms.append([pair[0],hinge(pair[0],pair[1],20.,19.,-1.),pair[1]])
	return {"hip":hip,"chest":chest,"head":head,"legs":joints,"arms":arms,"hand":hand,"tip":tip,"hit":hit,
		"mode":mode,"wind":wind,"age":t,"air":in_air,"open":opening,"force":force,"guard":mode=="COVER","flash":flash,
		"shine":(p.get("perfect",false) and t<5) or (braced>=0 and braced<6 and guard_hit.get("kind","")=="CATCH"),
		"limp":hurt,"lean":lean,"bend":bend,"swing":reach,"bob":bob,"loads":load,"dir":angle,"feet":legs}

func staged(p,k):
	var q=raw_pose(p,k)
	var age=k-p.get("transition",-999)
	if not p.has("source_pose") or age<0 or age>6 or q.flash or (p.brace.get("k",-1)==k and p.brace.kind!="HIT") or q.mode=="DOWN":return q
	var old=p.source_pose
	if old.face!=p.face:return q
	var prev=raw_pose(old,p.transition-1)
	var duration=3 if q.guard or q.mode=="TIP" else 5
	if q.mode=="STAGGER" or q.mode=="CRACK":duration=7
	var fac=smoothstep(0.,float(duration),float(age+1))
	if fac>=.999:return q
	for name in ["hip","chest","head","open"]:
		q[name]=lerp(prev[name],q[name],fac)
	var span=lerpf(prev.hand.distance_to(prev.tip),q.hand.distance_to(q.tip),fac)
	q.dir=lerp_angle(prev.dir,q.dir,fac)
	for j in 2:
		var u=q.arms[j]
		var a=prev.arms[j][0].lerp(u[0],fac)
		var z=prev.arms[j][2].lerp(u[2],fac)
		var b=a+(z-a).limit_length(38.98)
		q.arms[j]=[a,hinge(a,b,20.,19.,-1.),b]
		var r=q.hip+Vector2(3 if j else -3,0)
		var t=q.legs[j][2]
		var d=absf(r.x-t.x)
		r.y=maxf(r.y,t.y-sqrt(maxf(0.,45.9*45.9-d*d)))
		q.legs[j]=[r,hinge(r,t,24.,22.,1.),t]
	q.hand=q.arms[1][2]
	q.tip=q.hand+Vector2.from_angle(q.dir)*span
	q.hit=q.tip
	return q

func pose(p,k):
	var q=staged(p,k)
	if not p.has("nearby") or q.flash or q.mode=="DOWN":return q
	var other=p.nearby
	if other.dx<=0:return q
	var gap=float(other.dx)
	var separation=smoothstep(25.,96.,absf(other.height))
	# A raised sweep finishes at the upper edge of its lane as a jumper descends.
	if q.mode=="ARC" and other.height>28 and q.age>=13 and q.age<=29 and k-p.touch.get("k",-99)>8:
		var chase=smoothstep(13.,21.,q.age)*(1.-smoothstep(21.,29.,q.age))*smoothstep(28.,81.,other.height)
		var shoulder=q.arms[1][0]
		var wrist=q.hand.lerp(Vector2(clampf(gap-53.,22.,51.),-71),chase)
		q.hand=shoulder+(wrist-shoulder).limit_length(38.96)
		q.arms[1]=[shoulder,hinge(shoulder,q.hand,20.,19.,-1.),q.hand]
		var aim=Vector2(clampf(gap-13.,28.,109.),-81)
		q.tip=q.hand+(q.tip.lerp(aim,chase)-q.hand).limit_length(58.)
		q.dir=(q.tip-q.hand).angle()
		q.hit=q.tip
	if separation>=.999:return q
	var guard=minf(49.,roundf(gap*.47))
	var cap=gap-20.
	var reach=other.mode=="COVER" and absf(other.height)<58.
	if reach:cap=gap-guard-3.
	# In a guard the runner stops at its own side of the shared plane.
	if q.guard:
		cap=guard
	elif q.mode in ["WALK","IDLE","AIR"]:
		cap=minf(gap*.47,cap)
	elif q.wind:
		var n={"ARC":18,"FLOOD":10,"TIP":6}.get(q.mode,1)-q.age
		cap-=minf(5.,float(n)*1.15)
		if q.mode=="ARC":cap=lerpf(minf(gap*.47,cap),cap,smoothstep(9.,15.,q.age))
	if not reach and not q.guard:cap=lerpf(cap,maxf(cap,q.tip.x),separation)
	if p.brace.get("k",-1)==k and p.brace.kind!="HIT":return q
	cap=maxf(12.,cap)
	if q.tip.x<=cap:return q
	# Foreshorten into the depth axis, with the wrist following the same hinge.
	var hand=q.hand
	var shoulder=q.arms[1][0]
	var edge=cap-minf(16.,cap*.43)
	if hand.x>edge:
		hand.x=maxf(6.,edge)
		hand=shoulder+(hand-shoulder).limit_length(38.96)
		q.hand=hand
		q.arms[1]=[shoulder,hinge(shoulder,hand,20.,19.,-1.),hand]
	var v=q.tip-hand
	if v.x>.05:
		var factor=clampf((cap-hand.x)/v.x,0.,1.)
		var target=hand+v*factor
		# Preserve the high wind-up, pivot down to the actual contact height.
		if q.wind and q.mode=="ARC":
			var u=smoothstep(12.,18.,q.age)
			target.y=lerpf(q.tip.y,-53.,u)
		elif q.mode in ["WALK","IDLE","AIR"]:
			target.y=lerpf(q.tip.y,hand.y-32.,1.-factor)
		q.tip=target
		q.dir=(q.tip-hand).angle()
		q.hit=q.tip
	return q

func boot(points,near):
	var hip=points[0]
	var knee=points[1]
	var ankle=points[2]
	var trim=coat if near else hem
	var reflected=glow if near else MOSS
	stroke(hip,knee,NIGHT,13)
	stroke(knee,ankle,NIGHT,10)
	stroke(hip,knee,cloth,10)
	stroke(hip+Vector2(2,0),knee+Vector2(3,-2),hem,5)
	stroke(knee,ankle,DUSK if near else cloth,7)
	stroke(knee+Vector2(3,0),ankle+Vector2(2,-1),trim,2)
	stroke(knee+Vector2(4,2),ankle+Vector2(4,-3),reflected)
	for i in 4:
		var q=knee.lerp(ankle,.3+i*.155)
		stroke(q+Vector2(-3,1),q+Vector2(2,-1),crest if i==1 else NIGHT)
	point(knee,6,NIGHT)
	point(knee,5,hem)
	stroke(knee+Vector2(-3,-4),knee+Vector2(4,-3),trim,3)
	stroke(knee+Vector2(-3,-5),knee+Vector2(4,-4),reflected)
	jewel(knee.x+2,knee.y-1,2,crest if near else COPPER)
	var x=roundi(ankle.x)
	var y=roundi(ankle.y)+5
	stripe(x-5,y-7,10,7,NIGHT)
	stripe(x-6,y-4,15,5,NIGHT)
	stripe(x-1,y-3,12,4,NIGHT)
	stripe(x-4,y-7,8,4,trim)
	stripe(x-3,y-4,11,2,MOSS)
	stripe(x-4,y-2,14,1,crest if near else SILT)
	stripe(x+6,y-4,3,2,CHALK if near else MIST)
	stripe(x+10,y-4,1,3,NIGHT)
	line(x-4,y-8,x+3,y-7,crest)
	line(x+2,y-6,x+5,y-3,NIGHT,2)
	stripe(x-4,y,4,1,INK)
	stripe(x+5,y,6,1,INK)

func sleeve(joints,near):
	var s=joints[0]
	var e=joints[1]
	var h=joints[2]
	var rim=glow if near else coat
	var silk=coat if near else hem
	var a=(e-s).normalized()
	var u=Vector2(a.y,-a.x)
	stroke(s,e,NIGHT,13)
	stroke(e,h,NIGHT,10)
	point(s,7,NIGHT)
	stroke(s,e,hem,10)
	stroke(s+u*2,e+u*2,silk,6)
	stroke(s+u*5,e+u*4,rim)
	stroke(s-u*4,e-u*4,cloth,3)
	for j in 4:
		var m=s.lerp(e,.24+j*.135)
		stroke(m-u*4,m+u*3+a*2,cloth if j%2 else (crest if j==0 else silk))
	point(s,6,cloth)
	stroke(s-u*3-a*3,s+u*4-a*3,rim,2)
	for i in 3:
		var d=s+a*(i*3-2)
		stroke(d-u*6,d+u*5,silk if i==0 else hem,3)
		stroke(d-u*5-a,d+u*4-a,crest if i==0 else silk)
		point(d+u*4,1,crest if i==1 else rim)
	stroke(e,h,cloth,7)
	point(e,6,NIGHT)
	point(e,5,hem)
	jewel(e.x,e.y,3,silk)
	jewel(e.x,e.y,1,crest)
	var f=(h-e).normalized()
	var v=Vector2(f.y,-f.x)
	stroke(e+v*3,h+v*3,silk,2)
	stroke(e-v*2,h-v*2,DUSK,2)
	for j in 5:
		var d=e.lerp(h,.26+j*.13)
		stroke(d-v*3,d+v*3+f,crest if j==3 else (rim if j==4 else NIGHT))

func glove(h,angle,near):
	var u=Vector2.from_angle(angle)
	var v=Vector2(-u.y,u.x)
	point(h,5,NIGHT)
	point(h,4,cloth)
	for j in 4:
		var a=h+u*(j*1.8-2.7)
		stroke(a-v*2,a+v*2,hem if j%2 else coat)
		point(a-v*2,1,crest if near else COPPER)
		stroke(a+v*2,a+v*3,glow if near else coat)
	stroke(h+u*4-v*2,h-u-v,CHALK if near else MIST,2)
	stroke(h+u*3+v,h+u-v,PEACH)

func skirt(q,k):
	var root=q.hip
	var neck=q.chest
	var u=(neck-root).normalized()
	var v=Vector2(-u.y,u.x)
	var breeze=3.*sin(k*TAU/36.)+q.swing*8.
	# The lower pleats split over the two thighs. Threaded borders follow the seam.
	for j in 2:
		var knee=q.legs[j][1]
		var end=root.lerp(knee,.7)+Vector2((-9-breeze) if j==0 else 4,0)
		var start=root+Vector2(-6 if j==0 else 4,-5)
		var width=11 if j==0 else 9
		stroke(start,end,NIGHT,width*2+1)
		for i in range(-width+1,width):
			var pct=(i+width)/float(width*2)
			var color=cloth.lerp(hem,.6+.4*cos(16*pct))
			if i==width-1:color=glow
			if i%7==1:color=coat
			stroke(start+Vector2(i*.76,0),end+Vector2(i,(j*2-1)*i*.2),color,2)
		for i in [1,4]:
			stroke(end+Vector2(-width+1,-i+(1-j)*2),end+Vector2(width-1,-i+j*2),crest if i==1 else coat)
		jewel(end.x+3,end.y-7,2,crest)
		jewel(end.x+3,end.y-7,1,hem)
	stroke(root,neck,NIGHT,19)
	for j in range(-13,14):
		var h=root.lerp(neck,.5)+u*j
		var w=10+int(2.2*absf(j)/13.)
		stroke(h-v*(w+1),h+v*(w+1),NIGHT,2)
		stroke(h-v*w,h+v*w,hem,2)
		stroke(h-v*5,h+v*(w-1),coat,2)
		if j<6:stroke(h+v*2,h+v*4,hem,2)
		point(h+v*(w-1),1,glow)
	var left=neck-v*8
	var right=neck+v*8
	stroke(left,root+v*8,cloth,6)
	stroke(left,root+v*8,MIST,2)
	stroke(right,root-v*7,cloth,7)
	stroke(right,root-v*7,PAPER,2)
	stroke(right-v*2,root-v*9,crest)
	stroke(root-v*13,root+v*13,NIGHT,9)
	stroke(root-v*12,root+v*12,PLUM,6)
	for n in [-2,2]:stroke(root-v*12+u*n,root+v*12+u*n,crest)
	for i in range(-10,11,4):stroke(root+v*i-u,root+v*(i+1)+u,COPPER)
	var buckle=root+v*3
	jewel(buckle.x,buckle.y,5,NIGHT)
	jewel(buckle.x,buckle.y,4,crest)
	jewel(buckle.x,buckle.y,3,cloth)
	jewel(buckle.x,buckle.y,1,glow)
	for i in 2:
		var loop=buckle+Vector2(-6,1)
		for n in 8:
			var m=buckle+Vector2(-7-1.4*n-i*3+.84*sin(k*TAU/36.+n*.49),n*2+i*2)
			stroke(loop,m,crest if i else glow)
			loop=m
		jewel(loop.x,loop.y,2,crest)

func ribbons(q,k):
	var pressure=q.swing*.8+absf(q.lean)/25.
	for n in 2:
		var prev=q.chest+Vector2(-5,-1)
		for j in 16:
			var f=j/15.
			var wave=sin(f*7.-k*TAU/72.+n*.81)
			var offset=Vector2(-7-j*(3.4-n*.68+pressure),-2+12*f*f+wave*(1+5.*f)+6*n+pressure*f*(-12+n*6))
			var next=q.chest+offset
			stroke(prev,next,NIGHT,6-n)
			stroke(prev,next,coat if n==0 else hem,4-n)
			stroke(prev-Vector2(0,1),next-Vector2(0,1),glow if n==0 else crest)
			if j%4==2:point(next,1,crest)
			prev=next
		jewel(prev.x,prev.y,2,crest)

func umbrella(q,k):
	var h=q.hand
	var tip=q.tip
	var u=h.direction_to(tip)
	if u==Vector2.ZERO:u=Vector2.RIGHT
	var v=Vector2(-u.y,u.x)
	var o=q.open
	var shaft=h-u*14.
	var z=h.distance_to(tip)
	var buckle=shaft-v*2
	stroke(shaft,tip,NIGHT,5)
	stroke(shaft,tip,COPPER,3)
	stroke(shaft-v,tip-v,crest)
	for n in 4:
		var r=shaft+u*(2+n*2)
		stroke(r-v*2,r+v*2,hem)
	jewel(shaft.x,shaft.y,3,crest)
	jewel(shaft.x,shaft.y,1,cloth)
	# The runner folds the bamboo ribs around a single grip.
	var top=tip-u*minf(5.,.19*z)
	var handle=h+u*(minf(z*.23,12.)-3*o)
	var radius=5.+32.*o
	var wall=top.distance_to(handle)
	var tint=glow if q.shine or q.force>.2 else coat
	var rear=handle-u*3
	var rim=minf(wall*.4,8.)*o
	for j in range(-8,9,2):
		var y=float(j)/8.
		var edge=handle+v*(y*radius)+u*(rim*y*y)
		stroke(rear,edge,NIGHT,2)
		stroke(rear,edge,crest)
	for j in range(-roundi(radius),roundi(radius)+1):
		var y=j/radius
		var start=handle+v*j+u*(rim*y*y+.8*absf(y))
		var end=top+v*j-u*(wall*.74*y*y)
		var wave=cos(y*PI*6)
		var strength=clampf(.28+.27*wave+.27*(1.-y),.09,1.)
		var surface=hem.lerp(tint,strength)
		stroke(start,end,surface,2)
		stroke(end-u*.7,end+u*.4,tint,2)
		if j%3==0 and o>.4:point(start.lerp(end,.62),.5,crest)
	for j in range(-6,7):
		var r=j/6.
		var base=handle+v*(r*radius)+u*(rim*r*r+.8*absf(r))
		var peak=top+v*(r*radius)-u*(wall*.74*r*r)
		stroke(base,peak,cloth)
		stroke(peak,top,crest if j%2==0 else glow)
		if o>.55 and j%2==0:jewel(base.x,base.y,1,crest)
	for j in [-1,1]:
		var last=h.lerp(top,1.)
		for n in range(1,15):
			var f=j*n/14.
			var corner=top+v*(radius*f)-u*(wall*.74*f*f)
			stroke(last,corner,glow if q.shine else crest,2)
			last=corner
		var end=handle+v*(radius*j)+u*(rim+.8)
		stroke(last,end,NIGHT,2)
		stroke(last-v*j,end-v*j,tint)
	if o>.38:
		var left=handle-v*radius+u*rim
		var right=handle+v*radius+u*rim
		stroke(left,handle,cloth,2)
		stroke(right,handle,cloth,2)
		stroke(left+u,handle+u,crest)
		stroke(right+u,handle+u,crest)
		if q.shine:
			for j in [-1,1]:
				var b=handle+v*(radius*j)+u*rim
				jewel(b.x,b.y,3,AQUA)
				jewel(b.x,b.y,1,WHITE)
	else:
		for d in [.17,.74]:
			var pos=handle.lerp(top,d)
			var w=radius*(1.-d*.42)
			stroke(pos-w*v,pos+w*v,NIGHT,3)
			stroke(pos-w*v,pos+w*v,crest)
		stroke(handle-v*3,top-v,glow)
		stroke(handle+v*2,top+v,hem)
	stroke(top,tip,NIGHT,4)
	stroke(top,tip,INLAY,2)
	point(tip,1,WHITE)

func wash(q,k):
	# Metallic strokes end at the ferrule. Water continues the cut at long range.
	if q.force>0:
		for j in 5:
			var last=Vector2(-31,-37-j*3)
			for i in range(1,17):
				var t=i/16.
				var next=Vector2(-31+(90+99*q.force-j*5)*t,-52+(j-2)*(3+6*t)+sin(k*.23-t*7+j)*6+13*(1.-t))
				stroke(last,next,AQUA if j%2 else FROST,2 if j==2 else 1)
				if i%4==j%4:jewel(next.x,next.y,1,WHITE)
				last=next
	if q.mode=="ARC" and q.age>=14 and q.age<=24:
		var blend=clampf((q.age-14.)/4.,0.,1.)
		var end=q.dir-.02
		var begin=end-1.29*blend*clampf((27.-q.age)/5.,0.,1.)
		var last=q.hand
		for i in 21:
			var v=i/20.
			var p=q.hand+Vector2.from_angle(lerpf(begin,end,v))*(q.hand.distance_to(q.tip)-2.+sin(v*PI)*3.)
			if i>0:
				stroke(last,p,glow if i>9 else coat,2 if i>8 else 1)
				if i>4:stroke(last+Vector2(-1,2),p+Vector2(-1,2),WHITE)
			if i%5==0:jewel(p.x,p.y,1,crest)
			last=p
	if q.flash and q.hit.distance_to(q.tip)>1.1:
		var norm=q.tip.direction_to(q.hit)
		var side=Vector2(-norm.y,norm.x)
		for j in range(-3,4):
			var begin=q.tip+side*j*2
			stroke(begin,q.hit,WHITE if absi(j)<2 else glow if j%2 else crest)
		jewel(q.hit.x,q.hit.y,3,WHITE)

func cast_local(p,q,k):
	colors(p.id)
	facing=p.face
	blink=q.limp and q.age<5
	ear_flex=roundi(sin(k*TAU/36.)+clampf(q.lean*.15,-2.,1.))
	if q.mode=="DOWN" and not q.flash:
		for j in 2:
			var step=Vector2(8+j*10,-5-j)
			boot([Vector2(-18,-10),Vector2(-2+j*4,-14+5*j),step],j==1)
		line(-34,-11,-9,-9,NIGHT,16)
		line(-34,-11,-9,-9,hem,13)
		line(-32,-15,-9,-14,coat,6)
		line(-19,-15,-14,-4,crest,2)
		mask(-39,-13)
		q.hand=Vector2(6,-8)
		q.tip=Vector2(60,-7)
		umbrella(q,k)
		return
	wash(q,k)
	ribbons(q,k)
	boot(q.legs[0],false)
	boot(q.legs[1],true)
	sleeve(q.arms[0],false)
	skirt(q,k)
	stroke(q.chest,q.head,cloth,10)
	mask(q.head.x,q.head.y)
	var h=q.chest
	stroke(h+Vector2(-12,-2),h+Vector2(11,-4),NIGHT,7)
	stroke(h+Vector2(-12,-2),h+Vector2(10,-4),hem,5)
	stroke(h+Vector2(-12,-4),h+Vector2(10,-6),glow if not blink else coat,2)
	jewel(h.x-10,h.y-2,4,cloth)
	jewel(h.x-10,h.y-2,2,crest)
	if q.open>.36:sleeve(q.arms[0],false)
	glove(q.arms[0][2],q.dir,false)
	sleeve(q.arms[1],true)
	umbrella(q,k)
	glove(q.hand,q.dir,true)
	if q.wind:
		var tone=YOLK if q.mode=="ARC" else glow
		var anchor=q.head+Vector2(-15,-24 if not q.air else 0)
		jewel(anchor.x,anchor.y,5,NIGHT)
		jewel(anchor.x,anchor.y,4,tone)
		stripe(anchor.x,anchor.y-2,1,3,NIGHT)
		stripe(anchor.x,anchor.y+2,1,1,NIGHT)
	if q.limp:
		for n in 3:jewel(q.head.x-8+n*8,q.head.y-24+sin(k*.35+n)*2,2,crest)
	if q.shine and q.guard:
		for n in 5:
			var pos=q.hand.lerp(q.tip,.34+n*.11)+Vector2(0,-13+6*n)
			jewel(pos.x,pos.y,1,WHITE)
	ear_flex=0
	blink=false

func fighter(p,k,floor_y=271):
	var dst=board
	var q=pose(p,k)
	var beat=posmod(k,72)
	# An idle stance also depends on relative spacing and planted feet.
	# Moving silhouettes, contacts and mid-air poses are always rendered afresh.
	var cacheable=q.mode=="IDLE" and not q.air and p.get("trot",0)==0 and p.get("lift",0)==0 and not q.flash and k-p.get("transition",-888)>6
	var key=[p.id,p.face,beat,q.feet[0],q.feet[1],q.hand,q.tip,q.shine]
	var sprite
	if cacheable and pose_art.has(key):
		sprite=pose_art[key]
	else:
		board=Image.create(356,188,false,Image.FORMAT_RGBA8)
		board.fill(Color.TRANSPARENT)
		fpos=Vector2(178,169)
		cast_local(p,q,beat)
		sprite=board
		if cacheable:
			if pose_art.size()>=156:pose_art.erase(pose_art.keys()[0])
			pose_art[key]=sprite
		board=dst
	board.blit_rect_mask(sprite,sprite,Rect2i(0,0,356,188),Vector2i(roundi(p.x)-178,roundi(floor_y-p.y)-169))

func foot_spray(p,k):
	if p.y>0 or p.get("splash",0)<=0:return
	var n=p.splash
	for step in p.feet:
		if step.y>.25:continue
		for j in [-1,1]:
			var w=3+int((10-n)*1.24)
			var a=roundi(step.x)+j*(w+2)
			pen(a,273,a+j*(2+n),273,MIST)
			pen(a+j*n,270,a+j*(n+2),268-int(n*.36),AQUA)
			dot(a-j,266-n%3,WHITE)
