extends Node2D
const Play=preload("res://flow.gd")
const ScreenPaint=preload("res://lantern.gd")
const Sound=preload("res://rain.gd")
const COMMANDS={KEY_A:1,KEY_LEFT:1,KEY_D:2,KEY_RIGHT:2,KEY_W:4,KEY_UP:4,KEY_J:8,KEY_K:16,KEY_L:32,KEY_I:64}
const NAV_KEYS=[KEY_ENTER,KEY_V,KEY_F,KEY_H,KEY_Z]
const PAD_KEYS=[KEY_A,KEY_D,KEY_W,KEY_J,KEY_K,KEY_L,KEY_I,KEY_P,KEY_R]
var s=Play.new()
var art=ScreenPaint.new()
var voice=Sound.new()
var latched=0
var fingers={}
var tex
var dirty=true
var ghost_note=0
var step_count=0
func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(voice)
	queue_redraw()

func held():
	var code=0
	for v in fingers.values():code|=v
	return code

func clear_pad():
	fingers.clear()
	latched=0

func latch(token,code):
	var mask=held()
	fingers[token]=code
	latched|=code&~mask

func command(code,down,token):
	dirty=true
	if not down:
		fingers.erase(token)
		return
	if code==KEY_M:
		voice.muted=not voice.muted
		voice.silence()
		return
	if code==KEY_Q:
		s.port()
		clear_pad()
		return
	var page=s.phase
	if page=="PORT":
		if code in [KEY_A,KEY_LEFT]:s.choose(s.selected-1)
		elif code in [KEY_D,KEY_RIGHT]:s.choose(s.selected+1)
		elif code>=KEY_1 and code<=KEY_4:s.choose(code-KEY_1)
		elif code==KEY_H:s.guide()
		elif code==KEY_F:s.begin_study()
		elif code in [KEY_KP_ENTER,KEY_ENTER,KEY_SPACE]:s.begin()
		elif code==KEY_V:s.begin("TOUR")
		elif code==KEY_Z:
			if s.saved.is_empty():ghost_note=91
			else:s.begin("TAPE")
		if s.phase=="READY":voice.fire("GO")
		clear_pad()
		return
	if page=="GUIDE":
		if code in [KEY_H,KEY_ENTER,KEY_ESCAPE,KEY_SPACE]:s.port()
		return
	if page=="STUDY":
		if code==KEY_W:s.begin_study(not s.high)
		if code==KEY_D:s.adjust(1)
		if code==KEY_A:s.adjust(-1)
		if code==KEY_RIGHT:s.inspect_frame(1)
		if code==KEY_LEFT:s.inspect_frame(-1)
		if code in [KEY_1,KEY_2,KEY_3]:s.sample(code-KEY_1)
		if code==KEY_ESCAPE:s.port()
		return
	if code==KEY_R:
		clear_pad()
		s.begin()
		return
	if page in ["READY","BOUT","BREAK"]:
		if code in [KEY_ESCAPE,KEY_P]:
			s.hold()
			clear_pad()
			voice.silence()
		elif page!="BREAK" and code==KEY_X and s.source!="HANDS":
			s.takeover()
			clear_pad()
		elif page=="BOUT" and s.source=="HANDS" and COMMANDS.has(code):
			latch(token,COMMANDS[code])
		elif page=="READY" and s.source=="HANDS" and COMMANDS.has(code):
			fingers[token]=COMMANDS[code]
		return
	if page in ["MARK","RESULT","BETWEEN","ECHO"]:
		clear_pad()
		if code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			if page=="BETWEEN":s.next()
			else:s.begin()
		elif code==KEY_Z:s.begin("TAPE")
		elif code==KEY_ESCAPE:s.port()

func pick(x,y):
	if s.phase=="PORT":
		if x>=10 and x<631 and y>=270 and y<310:return KEY_1+clampi(int((x-12)/155.0),0,3)
		if x>=516 and y<52:return KEY_M
		if y>=312 and y<357:
			for i in ScreenPaint.NAV.size():
				var k=ScreenPaint.NAV[i]
				if x>=k[0] and x<k[0]+k[1]:return NAV_KEYS[i]
	if s.phase=="GUIDE":return KEY_H
	if s.phase=="STUDY":
		if y>=93 and y<113 and x>=47 and x<=157:return KEY_W
		if y>=276 and y<313 and x>=53 and x<450:
			s.cursor=clampi(roundi((x-56)/9.),0,43)
			s.inspect_frame(0)
			dirty=true
			return 0
		if y>=318 and y<=355:
			if x<344:return KEY_1+clampi(int((x-11)/111.),0,2)
			return KEY_LEFT if x<443 else (KEY_RIGHT if x<541 else KEY_Q)
		if y>=64 and y<=90 and x<184:return KEY_A if x<102 else KEY_D
	if s.phase in ["READY","BOUT"]:
		if y>=65 and y<=92 and x>=443:return KEY_X if s.source!="HANDS" else (KEY_P if x<535 else KEY_Q)
		if y>=312 and y<357:
			for j in ScreenPaint.PAD.size():
				var k=ScreenPaint.PAD[j]
				if x>=k[0] and x<k[0]+k[1]:
					if j==6 and s.source!="HANDS":return KEY_X
					return PAD_KEYS[j]
	if s.phase=="BREAK" and y>=188 and y<231 and x>=140 and x<500:
		return KEY_P if x<261 else (KEY_R if x<373 else KEY_Q)
	if s.phase in ["MARK","RESULT","BETWEEN","ECHO"] and y>=188 and y<232 and x>=137 and x<500:
		return KEY_ENTER if x<294 else (KEY_Z if x<396 else KEY_Q)
	if s.phase in ["MARK","RESULT","BETWEEN","ECHO","BREAK"] and y>315 and x>198 and x<442:return KEY_Q if x<307 else KEY_R
	return 0

func pointer(pos,down,token,drag=false):
	if not down:
		fingers.erase(token)
		return
	if drag and not fingers.has(token) and s.phase!="STUDY":return
	var k=pick(pos.x*.5,pos.y*.5)
	if drag:
		if COMMANDS.has(k):latch(token,COMMANDS[k])
		else:fingers.erase(token)
	elif k:command(k,true,token)

func _input(ev):
	if ev is InputEventKey and not ev.echo:
		command(ev.keycode,ev.pressed,10000+ev.keycode)
	elif ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:
		pointer(ev.position,ev.pressed and not ev.canceled,-1)
	elif ev is InputEventMouseMotion and (ev.button_mask&MOUSE_BUTTON_MASK_LEFT):
		pointer(ev.position,true,-1,true)
	elif ev is InputEventScreenTouch:pointer(ev.position,ev.pressed and not ev.canceled,-10-ev.index)
	elif ev is InputEventScreenDrag:pointer(ev.position,true,-10-ev.index,true)

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		clear_pad()
		if s.phase in ["READY","BOUT"]:s.hold()
		voice.silence()
		dirty=true

func push_tick():
	var page=s.phase
	var old_age=s.d.age
	var used=s.tick(latched|held())
	if used:latched=0
	if s.phase!=page:
		dirty=true
		if s.phase!="BOUT":clear_pad()
		if s.phase=="BOUT":voice.fire("GO")
	elif s.phase=="BOUT" and s.d.age!=old_age:
		if not s.d.changes.is_empty():voice.fire(s.d.changes[-1].kind)
		elif used:
			for fighter in s.d.team:
				if fighter.t==1:
					if fighter.act=="AIR":voice.fire("HOP")
					else:voice.fire(fighter.act)
	if ghost_note:ghost_note-=1
	step_count+=1

func _physics_process(_delta):
	push_tick()
	if dirty or s.phase=="BOUT" or (step_count%2==0 and s.phase in ["PORT","READY"]):
		queue_redraw()
		dirty=false

func capture():
	var image=art.render(s,voice.muted)
	if s.phase=="PORT" and ghost_note>0:
		art.banner_text(320,229,"FINISH A ROUND TO SAVE A FILM",YOLK_COLOR)
	return image

const YOLK_COLOR=Color("ffd575")
func _draw():
	if DisplayServer.get_name()=="headless":return
	var pic=capture()
	if tex==null:tex=ImageTexture.create_from_image(pic)
	else:tex.update(pic)
	draw_texture_rect(tex,Rect2(0,0,1280,720),false)
