extends "res://starter/cast.gd"
const PAD=[[9,58,"A","LEFT",1],[72,58,"D","RIGHT",2],[135,66,"W","JUMP",4],[209,74,"J","TIP",8],[288,74,"K","ARC",16],[367,78,"L","GUARD",32],[450,78,"I","FLOOD",64],[535,43,"P","II",0],[583,48,"R","NEW",0]]
const NAV=[[12,146,"ENTER","FIGHT"],[163,139,"V","WATCH"],[307,150,"F","TIMING"],[462,83,"H","KEYS"],[550,78,"Z","LAST"]]
const PANELS=["SHOWER","SQUALL","LESSON","SHELL"]
func footer(x,y,w,key,title,col,active=false,h=35):
	patch(x,y,w,h,col,active)
	rangebar(x+5,y+int((h-17)/2),7+key.length()*6,17,col if active else PINE,2)
	msg(x+9,y+int((h-7)/2),key,NIGHT if active else WHITE)
	var lead=x+17+key.length()*6
	msg(lead+int((x+w-lead)/2)-1,y+int((h-7)/2),title,col if active else PAPER,1,1)

var portraits={}
func portrait(x,y,id):
	if not portraits.has(id):
		var save=board
		board=Image.create(64,56,false,Image.FORMAT_RGBA8)
		board.fill(Color.TRANSPARENT)
		colors(id)
		facing=1 if id==0 else -1
		fpos=Vector2(32,28)
		blink=false
		ear_flex=0
		mask(0,0)
		portraits[id]=board
		board=save
	board.blit_rect_mask(portraits[id],portraits[id],Rect2i(0,0,64,56),Vector2i(x-32,y-28))

func banner_text(x,y,line,col):
	var w=line.length()*6+21
	rangebar(x-(w>>1),y-4,w,16,NIGHT,3)
	msg(x,y,line,col,1,1)
	bit(x-(w>>1),y+3,2,col)
	bit(x+(w>>1),y+3,2,col)

func port(s):
	title(320,28,"STORMFOLD",6,PAPER,BERRY)
	banner_text(320,87,"THE UMBRELLA DUEL",YOLK)
	for i in 4:
		var x=12+155*i
		var active=i==s.selected
		var c=[AQUA,PINK,YOLK,PEACH][i]
		patch(x,270,150,38,c,active)
		msg(x+9,278,"0"+str(i+1),c)
		msg(x+29,278,PANELS[i],WHITE,1,0,2)
		msg(x+9,292,s.SKILL[i],c if active else MIST)
		if active:
			bit(x+134,283,5,c)
			bit(x+134,283,2,NIGHT)
	banner_text(320,244,"A / D  PICK A MODE",PAPER)
	for i in NAV.size():
		var p=NAV[i]
		footer(p[0],315,p[1],p[2],p[3],AQUA if i==0 else YOLK,i==0 or (i==4 and not s.saved.is_empty()))
	if not s.saved.is_empty():bit(620,320,3,AQUA)
	for i in [0,1]:
		var p=s.d.team[i]
		var x=137 if i==0 else 503
		banner_text(x,143,"YUE / FOX" if i==0 else "YAN / HERON",PAPER)

func manual():
	patch(41,15,558,328,AQUA,true)
	title(320,32,"ON THE BRIDGE",3,PAPER,OCEAN,0)
	msg(320,69,"MOVE IN. READ THE FLASH. TURN THEIR STRIKE INTO RAIN.",YOLK,1,1)
	var columns=[
		[["A  D","MOVE  /  FACE YOUR RIVAL"],["W","JUMP  /  J IN THE AIR"],["J","TIP    6 TICKS    9 DMG"],["K","ARC   18 TICKS   22 DMG"],["L","OPEN AND HOLD TO GUARD"],["I","FLOOD    2 RAIN   28 DMG"]],
		[["P","PAUSE  /  RESUME"],["R","NEW MATCH"],["Q","RETURN TO DOCK"],["F","FRAME STUDY AT THE DOCK"],["V","WATCH     X TO TAKE OVER"],["Z","PLAY THE LAST ROUND"]]]
	for i in 2:
		for j in 6:
			var entry=columns[i][j]
			var x=64+i*264
			var y=90+j*24
			var tone=AQUA if i==0 else PEACH
			rangebar(x,y,35,17,PINE,3)
			msg(x+17,y+5,entry[0],tone,1,1)
			msg(x+46,y+5,entry[1],PAPER)
	box(62,238,514,1,PINE)
	msg(320,248,"CATCH ON THE FIRST 5 TICKS OF A FRESH GUARD. W SWAPS THE STUDY.",AQUA,1,1)
	msg(320,264,"RE-ARM IN 23 TICKS. EARLY GUARDS LOSE RIBS. EMPTY RIBS BREAK.",PAPER,1,1)
	msg(320,280,"FIRST TO 2 ROUNDS. AT TIME, HIGHER HP WINS. TIES REPEAT.",PAPER,1,1)
	banner_text(320,312,"H / ENTER    BACK TO DOCK",YOLK)

func health(p,score):
	var right=p.id==1
	var tint=PINK if right else AQUA
	var side=582 if right else 58
	var x=side-214 if right else side
	var sx=-1 if right else 1
	var val=p.hp*2
	var number=1 if right else 0
	patch(362 if right else 7,8,271,52,tint)
	portrait(607 if right else 33,36,p.id)
	msg(side,13,"YAN" if right else "YUE",PAPER,1,number*2,2)
	msg(side+sx*211,13,"%03d"%p.hp,WHITE,1,2-number*2)
	for j in 2:
		var a=side+sx*(46+j*13)
		bit(a,16,5,MIST)
		bit(a,16,4,YOLK if score>j else NIGHT)
	rangebar(x,24,214,12,NIGHT,2)
	box(x+6,26,200,8,Color("4b304f"))
	if val>0:
		var xx=x+6+(200-val if right else 0)
		box(xx,26,val,8,tint)
		box(xx,26,val,2,PAPER)
		box(xx,33,val,1,BERRY if right else OCEAN)
	for i in range(1,10):box(x+6+i*20,27,1,7,NIGHT)
	msg(side,43,"RIB",MIST,1,2 if right else 0)
	var start=x+80 if right else x+24
	box(start,42,110,8,NIGHT)
	var span=p.ribs*3
	if span>0:box(start+1+(108-span if right else 0),44,span,4,YOLK if p.ribs>12 else PINK)
	for j in 3:
		var k=side+sx*(146+13*j)
		drop(k,47,4,AQUA if p.dew>j else PINE)
	if p.cool>0:box(side-211 if right else side+182,45,mini(p.cool,23),3,BERRY)
	elif p.dew>=2:msg(side+sx*190,43,"GO",YOLK,1,1)
	else:star(side+sx*195,46,4,YOLK)

func hud(s):
	var d=s.d
	for i in 2:health(d.team[i],s.score[i])
	patch(281,6,78,56,YOLK,true)
	msg(320,12,"RD %02d"%s.round_no,YOLK,1,1)
	msg(320,25,"%02d"%ceili(d.clock/60.),PAPER,4,1)
	var left=PANELS[s.selected]
	if s.phase=="STUDY":left="TIMING"
	elif s.source=="TOUR":left+=" / SHOW"
	elif s.source=="TAPE":left+=" / FILM"
	elif s.switched>=0:left+=" / YOUR TURN"
	if s.phase in ["READY","BOUT"]:
		var high_air=maxi(d.team[0].y,d.team[1].y)>71
		banner_text(93,295 if high_air else 75,left,PAPER)
		var prompt="P  PAUSE    Q  DOCK" if s.source=="HANDS" else "X  TAKE OVER"
		if not high_air or not silent_status:banner_text(542,295 if high_air else 75,prompt,AQUA)
		if s.selected>=2 and not high_air:
			var status="CATCH TWICE / I  FLOOD" if s.selected==2 else "K  HIT THEIR GUARD TWICE"
			banner_text(320,83,status,YOLK)
			if s.rate==3:banner_text(320,102,"1/3 SPEED",PAPER)

func hit_flash(d):
	for j in range(maxi(0,d.report.size()-4),d.report.size()):
		var e=d.report[j]
		var t=d.live-e.stamp
		if t>14 or t<0:continue
		var col={"HIT":YOLK,"CATCH":AQUA,"COVER":MIST,"BREAK":PINK}[e.kind]
		var x=e.world_x
		var y=271-e.world_y
		if e.kind=="CATCH":
			for i in 4:
				drop(x-23+i*11,y-13-(i%3)*11-t*2,3,AQUA)
		for i in 11:
			var a=Vector2.from_angle(TAU*i/11.0+.3)
			var u=7+t*2
			var v=u+int((15-t)*(.34+(i%3)*.28))
			pen(x+a.x*u,y+a.y*u,x+a.x*v,y+a.y*v,col,2 if t<7 else 1)
		if t<=4:star(x,y,7-t,PAPER)
	for i in 2:
		if not d.pulse[i]:continue
		var p=d.team[i]
		var x=clampi(p.x-34*p.face,57,583)
		var y=clampi(139-p.y-int((38-d.pulse[i])*.47),115,190)
		if p.y>23:x=clampi(p.x-66*p.face,57,583)
		banner_text(x,y,d.label[i],AQUA if i==0 else PEACH)

func study(s):
	var d=s.d
	var res="WAIT"
	if not d.report.is_empty():res=d.report[0].kind
	if s.high and s.cursor>=22 and res=="WAIT":res="CLEAR"
	banner_text(102,99,"W  TRY GUARD" if s.high else "W  TRY JUMP",PAPER)
	banner_text(102,76,("W ON FRAME %02d" if s.high else "L ON FRAME %02d")%(s.offset+1),AQUA)
	banner_text(102,122,"FRAME %02d / 43"%s.cursor,PAPER)
	# Two independent scales: input frames include freeze, live steps count motion.
	var state_tag="HOLD %d"%d.freeze if d.freeze else ("LIVE %02d"%d.live)
	banner_text(539,99,state_tag,MIST)
	var height=d.team[0].y
	if s.high:
		banner_text(539,122,"Y %03d   LIMIT 081"%height,AQUA if height>81 else PEACH)
	else:
		var age=d.team[0].t if d.team[0].act=="COVER" else 0
		var win=age>0 and age<=5
		banner_text(539,122,("OPEN %02d  /  05"%age) if age else "CLOSED",AQUA if win else PEACH)
	banner_text(539,76,"ARC 19-22 / "+res,YOLK)
	patch(10,274,619,40,AQUA)
	msg(24,283,"HIGH" if s.high else "OPEN",AQUA)
	msg(24,298,"ARC",PEACH)
	for j in range(1,44):
		var x=52+j*9
		var row=s.timeline[s.offset if s.high else s.offset-10][j].team[0]
		var lit=row.y>81 if s.high else (j>s.offset and j<=s.offset+5)
		box(x,282,8,9,AQUA if lit else (OCEAN if j>s.offset else PINE))
		box(x,297,8,9,PINK if j>=19 and j<=22 else (PEACH if j<19 else SHADOW))
		if j==s.cursor:
			box(x+3,278,2,32,WHITE)
			bit(x+3,277,3,WHITE)
	msg(461,283,"HP %03d  RIB %02d  RAIN %d"%[d.team[0].hp,d.team[0].ribs,d.team[0].dew],PAPER)
	msg(461,299,"A/D SHIFT   Q DOCK",MIST)
	for i in 3:
		footer(11+i*111,320,106,str(i+1),["EARLY","CLEAR" if s.high else "CATCH","LATE"][i],AQUA,s.offset==([0,1,12] if s.high else [13,14,19])[i],33)
	footer(346,320,93,"<","BACK",PAPER,false,33)
	footer(445,320,93,">","NEXT",PAPER,false,33)
	footer(544,320,85,"Q","EXIT",YOLK,false,33)

func pads(s):
	for j in PAD.size():
		var r=PAD[j]
		if j==6 and s.source!="HANDS" and s.phase in ["BOUT","READY"]:
			footer(r[0],315,r[1],"X","PLAY",YOLK,true)
			continue
		var c=AQUA if j<3 or j==5 else PEACH
		footer(r[0],315,r[1],r[2],r[3],c,(s.held&r[4])!=0 or (j==6 and s.d.team[0].dew>=2))
	if s.phase not in ["BOUT","READY"]:return
	var p=s.d.team[0]
	var hint="OPEN L ON IMPACT" if p.cool==0 else "RE-ARM %02d"%p.cool
	if p.dew>=2:hint="I READY / 2 RAIN"
	if s.phase=="BOUT" and s.d.team[1].act=="ARC" and s.d.team[1].t<=18 and s.selected==2:
		var dt=19-s.d.team[1].t
		hint="L NOW" if dt<=5 else "WAIT  %02d"%(dt-5)
	banner_text(320,295,hint,YOLK if p.dew>=2 or hint=="L NOW" else PAPER)
	if s.source=="HANDS" and silent_status:banner_text(548,295,"M  MUTED",MIST)

func result(s):
	patch(120,79,400,169,AQUA,true)
	var h=s.banner
	if s.phase=="BREAK":h="PAUSED"
	title(320,98,h,3,PAPER,OCEAN,0)
	if s.phase=="BREAK":
		msg(320,140,"THE FIGHT AND INPUT CLOCK ARE STOPPED",MIST,1,1)
		msg(320,160,"P  RESUME     R  NEW MATCH     Q  EXIT",AQUA,1,1)
		footer(153,193,104,"P","RESUME",AQUA,true)
		footer(266,193,104,"R","RETRY",PEACH)
		footer(380,193,104,"Q","DOCK",PAPER)
		return
	var p=s.d.team[0]
	msg(320,134,"%s   %d - %d    HP %03d / %03d   TICK %04d"%[s.d.finish if s.d.finish!="" else "DRILL",s.score[0],s.score[1],p.hp,s.d.team[1].hp,s.d.age],YOLK,1,1)
	msg(320,152,"DAMAGE %d    CATCH %d    FLOOD %d    BREAK %d"%[p.stats.damage,p.stats["catch"],p.stats.flood,p.stats["break"]],PAPER,1,1)
	msg(320,170,"TIP %d   ARC %d   GUARD %d   BEST CHAIN %d"%[p.stats.tip,p.stats.arc,p.stats.cover,p.stats.best],MIST,1,1)
	footer(145,193,144,"ENTER","NEXT" if s.phase=="BETWEEN" else "RETRY",AQUA,true)
	footer(298,193,91,"Z","FILM",PEACH)
	footer(398,193,91,"Q","DOCK",PAPER)

var silent_status=false
func render(s,silent=false):
	silent_status=silent
	world(s.selected>=2 or s.phase=="STUDY")
	var k=s.total if s.phase in ["PORT","GUIDE","READY"] else s.d.live
	weather(k)
	if s.phase=="GUIDE":
		manual()
		return board
	for p in s.d.team:
		oval(p.x,272,37-int(p.y*.13),4,NIGHT)
		oval(p.x,273,27-int(p.y*.13),2,PINE)
	for p in s.d.team:fighter(p,k)
	for p in s.d.team:foot_spray(p,k)
	if s.phase=="PORT":port(s)
	else:
		hit_flash(s.d)
		hud(s)
		if s.phase=="STUDY":study(s)
		else:
			if s.phase in ["BOUT","READY"]:pads(s)
			else:banner_text(320,328,"Q  DOCK     R  NEW MATCH",MIST)
			if s.phase=="READY":
				var display="READY" if s.timer>16 else "FIGHT"
				title(320,126,display,4,PAPER,BERRY)
			if s.phase in ["RESULT","BETWEEN","BREAK","MARK","ECHO"]:result(s)
	if s.phase=="PORT":banner_text(567,31,"M "+("OFF" if silent else "SFX"),MIST)
	return board
