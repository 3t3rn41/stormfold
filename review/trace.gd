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
		if flow.phase=="BOUT" and c.age%3==0:
			paint.world(true)
			for p in c.team:paint.fighter(p,c.age)
			var pixels=paint.board.get_data()
			paint.world(true)
			for p in c.team:paint.cast_local(p,posmod(c.age,48))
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
	assert(seen>38)
	assert(paint.pose_art.size()<=128)
	var t=Time.get_ticks_usec()
	for j in 64:paint.render(flow)
	print("RESULT PASS | atlas ",seen," matching layers | fixed frame us ",int((Time.get_ticks_usec()-t)/64))
	quit()
