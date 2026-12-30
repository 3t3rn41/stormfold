extends Node2D
# Pose catalogue only. Install by copying kit.godot one level up as project.godot.
const Paint=preload("res://starter/cast.gd")
const PHASES=["IDLE","WALK","TIP","ARC","COVER","FLOOD","AIR","HURT"]
var age=0
var demo=0
var paused=false
var paint=Paint.new()
var tex
func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()
func pose(side,frame):
	var choice=PHASES[demo]
	var span=[72,32,20,43,44,36,30,22][demo]
	var t=posmod(frame,span)
	var drift=0
	if choice=="WALK":drift=4*(t if t<=16 else 32-t)-32
	var rise=maxi(0,int(t*(29-t)/2)) if choice=="AIR" else 0
	return {"id":side,"x":(176+drift) if side==0 else (464-drift), "y":rise,"face":1 if side==0 else -1,
		"act":choice,"t":t+1,"perfect":true,"pace":posmod(drift+32,64),"vy":14-t,"lock":22}
func _input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_SPACE:paused=not paused
		if ev.keycode==KEY_RIGHT:demo=(demo+1)%PHASES.size()
		if ev.keycode==KEY_LEFT:demo=posmod(demo-1,PHASES.size())
		if ev.keycode==KEY_PERIOD:age+=1
		if ev.keycode>=KEY_1 and ev.keycode<=KEY_8:demo=ev.keycode-KEY_1
		queue_redraw()
func _physics_process(_delta):
	if paused:return
	age+=1
	queue_redraw()
func plate():
	paint.world()
	paint.weather(age)
	for j in 2:paint.fighter(pose(j,age),age)
	paint.title(320,21,"POSE BOOK",4,paint.PAPER,paint.BERRY)
	paint.rangebar(227,66,186,19,paint.INK)
	paint.msg(320,72,"STARTER MATERIALS",paint.YOLK,1,1,2)
	for i in 8:
		paint.patch(9+i*78,285,73,32,paint.AQUA,i==demo)
		paint.msg(45+i*78,292,"0"+str(i+1),paint.YOLK,1,1)
		paint.msg(45+i*78,304,PHASES[i],paint.PAPER,1,1)
	paint.msg(320,333,"1-8  POSE    SPACE  HOLD    .  STEP    TICK %02d"%((pose(0,age).t-1)),paint.MIST,1,1)
	return paint.board
func _draw():
	if DisplayServer.get_name()=="headless":return
	var img=plate()
	if tex==null:tex=ImageTexture.create_from_image(img)
	else:tex.update(img)
	draw_texture_rect(tex,Rect2(0,0,1280,720),false)
