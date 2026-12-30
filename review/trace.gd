extends SceneTree
const Display=preload("res://lantern.gd")
const Play=preload("res://flow.gd")
func _init():
	var paint=Display.new()
	var flow=Play.new()
	flow.choose(2)
	flow.begin("TOUR")
	var seen=0
	for j in 270:
		var c=flow.d
		if flow.phase=="BOUT":
			paint.world(true)
			for p in c.team:paint.fighter(p,c.live)
			var pixels=paint.board.get_data()
			paint.world(true)
			for p in c.team:
				paint.fpos=Vector2(p.x,271-p.y)
				paint.cast_local(p,paint.pose(p,c.live),posmod(c.live,72))
			if pixels!=paint.board.get_data():
				var raw=paint.board.get_data()
				var num=0
				for jx in range(0,raw.size(),4):
					if raw.decode_u32(jx)!=pixels.decode_u32(jx):
						if num<4:print("BAD ",(jx>>2)%640," ",int(jx/2560)," ",pixels.decode_u32(jx)," ",raw.decode_u32(jx))
						num+=1
				print("MISMATCH ",c.age," ",num," ",c.team[1].act)
				quit(1)
				return
			seen+=1
		flow.tick(0)
	assert(seen==125)
	assert(paint.pose_art.size()<=156)
	var t=Time.get_ticks_usec()
	for j in 64:paint.render(flow)
	print("RESULT PASS | atlas ",seen," matching layers | fixed frame us ",int((Time.get_ticks_usec()-t)/64))
	flow=Play.new()
	flow.choose(1)
	flow.begin("TOUR")
	var active=0
	var elapsed=0
	for j in 440:
		flow.tick(0)
		if flow.phase!="BOUT":continue
		var u=Time.get_ticks_usec()
		paint.render(flow)
		elapsed+=Time.get_ticks_usec()-u
		active+=1
	print("BOUT ",active," frames | active average us ",int(elapsed/maxi(1,active)))
	quit()
