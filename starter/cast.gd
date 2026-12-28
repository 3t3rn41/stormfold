extends "res://starter/roof.gd"
# A moon fox and a red-crowned heron. Coordinates face local positive X.
var fpos=Vector2.ZERO
var facing=1
var coat=JADE
var glow=AQUA
var hem=OCEAN
var cloth=PINE
var crest=YOLK
var reverse=false
var blink=false

func stripe(x,y,w,h,c):
	box(fpos.x+(x if facing>0 else -x-w+1),fpos.y+y,w,h,c)

func line(a,b,x,y,c,w=1):
	pen(fpos.x+facing*a,fpos.y+b,fpos.x+facing*x,fpos.y+y,c,w)

func bead(x,y,r,c):
	disk(fpos.x+facing*x,fpos.y+y,r,c)

func jewel(x,y,r,c):
	bit(fpos.x+facing*x,fpos.y+y,r,c)

func colors(id):
	reverse=id==1
	coat=BERRY if reverse else JADE
	glow=Color("ff8e76") if reverse else AQUA
	hem=Color("7a295c") if reverse else OCEAN
	crest=Color("ffcb89") if reverse else YOLK
	cloth=Color("462447") if reverse else Color("143858")

func mask(x,y):
	var h=fpos
	fpos=h+Vector2(x*facing,y)
	var fur=PAPER if not blink else WHITE
	if reverse:
		for i in 3:
			line(-4,-8,-21-i*3,-16+i*5,NIGHT,6)
			line(-4,-8,-21-i*3,-16+i*5,glow if i==0 else coat,3)
		bead(-2,-3,17,NIGHT)
		bead(-2,-4,15,cloth)
		line(-15,-12,-3,-19,hem,4)
		line(-9,-16,6,-18,coat,4)
		stripe(-6,-20,12,5,PINK)
		stripe(-2,-20,7,1,PEACH)
		for i in 12:
			stripe(-4+i,-12+i,16-i,2,fur)
		line(-4,-11,9,-7,fur,6)
		line(-11,-9,-5,3,fur,5)
		for i in 15:
			var n=8-int(i*.5)
			stripe(8+i,-3+int(i*.16),1,n,NIGHT)
			if i<13:stripe(8+i,-3+int(i*.16),1,maxi(1,n-2),crest)
		line(6,-3,18,-1,PEACH,2)
		stripe(-7,-6,16,5,NIGHT)
		line(-9,-7,4,-4,NIGHT,3)
		line(2,-4,8,-3,glow,2)
		stripe(4,-4,3,2,WHITE)
		line(-12,0,-19,6,fur,4)
		line(-11,2,-12,9,fur,5)
		stripe(-6,3,8,3,hem)
		stripe(-18,-7,4,8,YOLK)
		stripe(-17,0,2,9,PEACH)
	else:
		bead(-3,-2,18,NIGHT)
		for j in [-1,1]:
			var ex=-4+j*10
			var tip=ex+j*6
			line(ex,-12,tip,-28,NIGHT,7)
			line(ex,-12,tip,-26,fur,5)
			line(ex,-13,tip-j,-22,BERRY,2)
		bead(-2,-2,16,cloth)
		bead(0,-4,15,fur)
		for i in 3:
			line(-10,-1+i*2,-19-i*2,1+i*5,NIGHT,6)
			line(-8,-2+i*3,-18-i*2,i*5,fur,3)
		stripe(8,-3,9,9,fur)
		stripe(13,-1,6,5,fur)
		stripe(16,-1,4,3,NIGHT)
		line(9,6,15,4,PEACH,2)
		stripe(-10,6,16,5,Color("ddbaa7"))
		line(-9,-9,1,-4,coat,3)
		line(-11,-4,-2,-2,BERRY,2)
		line(-4,-4,10,-2,NIGHT,5)
		stripe(5,-4,5,3,JADE)
		stripe(7,-4,2,2,INK)
		stripe(-9,1,5,2,PINK)
		stripe(-15,-10,7,4,OCEAN)
		line(-10,-12,7,-14,coat,3)
		jewel(-3,-14,3,crest)
		jewel(-3,-14,1,NIGHT)
		line(-15,-6,-17,4,crest,2)
	fpos=h

func boot(x,y,kx,ky):
	line(-3,-33,kx,ky,NIGHT,15)
	line(kx,ky,x,y-5,NIGHT,12)
	line(0,-34,kx,ky,cloth,11)
	line(kx,ky,x,y-6,hem,8)
	line(kx,ky,x,y-8,coat,3)
	bead(kx,ky,5,cloth)
	line(kx-4,ky-3,kx+4,ky-3,glow,2)
	stripe(x-5,y-8,10,8,NIGHT)
	stripe(x-5,y-5,16,6,NIGHT)
	stripe(x-3,y-5,12,3,cloth)
	stripe(x-6,y-9,11,3,crest)
	stripe(x+6,y-4,5,2,PAPER)
	stripe(x-5,y,16,1,hem)

func sleeve(sx,sy,ex,ey,hx,hy):
	line(sx,sy,ex,ey,NIGHT,15)
	line(ex,ey,hx,hy,NIGHT,11)
	line(sx,sy,ex,ey,hem,11)
	line(sx,sy-3,ex,ey-3,coat,6)
	line(ex,ey,hx,hy,cloth,7)
	bead(ex,ey,6,cloth)
	jewel(ex,ey,4,coat)
	bead(hx,hy,6,NIGHT)
	bead(hx,hy,4,hem)
	jewel(hx,hy,2,crest)
	line(hx-4,hy-5,hx-4,hy+3,glow,2)

func canopy(hx,hy,dir,opened,stretch,shine=false):
	var orig=fpos
	fpos+=Vector2(facing*hx,hy)
	var unit=Vector2.from_angle(dir)
	var cross=Vector2(-unit.y,unit.x)
	var span=45 if opened else 57+stretch
	var tip=unit*span
	var shaft=unit*(-17)
	line(shaft.x,shaft.y,tip.x,tip.y,NIGHT,5)
	line(shaft.x,shaft.y,tip.x,tip.y,YOLK,2)
	jewel(shaft.x,shaft.y,3,crest)
	if opened:
		var rim=unit*18.0
		for i in range(-38,39):
			var h=39-int((i*i)*.0153)
			var edge=rim+cross*i
			var pt=unit*h+cross*i
			var col=coat if (absi(i)/9)%2==0 else hem
			if shine:col=glow if (absi(i)/9)%2==0 else coat
			line(edge.x,edge.y,pt.x,pt.y,col,2)
			line(pt.x,pt.y,pt.x+2*unit.x,pt.y+2*unit.y,glow,2)
			if i%12==0:line(edge.x,edge.y,tip.x-4*unit.x,tip.y-4*unit.y,PAPER if shine else crest,1)
		line(rim.x-39*cross.x,rim.y-39*cross.y,rim.x+39*cross.x,rim.y+39*cross.y,NIGHT,3)
		line(rim.x-37*cross.x,rim.y-37*cross.y,rim.x+37*cross.x,rim.y+37*cross.y,crest)
		jewel(tip.x,tip.y,4,PAPER)
	else:
		for i in range(14,span-3):
			var w=2+int((span-i)*.116)
			var p=unit*i
			var a=p-cross*w
			var b=p+cross*w
			line(a.x,a.y,b.x,b.y,hem if i%9<6 else coat,2)
			if i in [17,18,span-7,span-6]:line(a.x,a.y,b.x,b.y,crest,2)
			if i<span-10:line(a.x,a.y,a.x,a.y-1,glow,2)
		line(tip.x,tip.y,tip.x+6*unit.x,tip.y+6*unit.y,PAPER,3)
	fpos=orig

var pose_art={}
func fighter(p,k,floor_y=271):
	# Local silhouette atlas. World position, height and scrolling stay free.
	var beat=int(posmod(k,48)/3)*3
	var t=p.t
	if p.act not in ["TIP","ARC","FLOOD"]:
		t=mini(t,6)
	var key="%d/%d/%s/%d/%d/%d/%d"%[p.id,p.face,p.act,t,int(p.y>0),int(p.perfect),beat]
	var dst=board
	if not pose_art.has(key):
		var item=p.duplicate()
		item.x=161
		item.y=int(p.y>0)
		item.t=t
		board=Image.create(324,234,false,Image.FORMAT_RGBA8)
		board.fill(Color.TRANSPARENT)
		cast_local(item,beat,178+item.y)
		if pose_art.size()>=128:pose_art.erase(pose_art.keys()[0])
		pose_art[key]=board
		board=dst
	var sprite=pose_art[key]
	board.blit_rect_mask(sprite,sprite,Rect2i(0,0,324,234),Vector2i(p.x-161,floor_y-p.y-178))

func cast_local(p,k,floor_y=271):
	fpos=Vector2(p.x,floor_y-p.y)
	facing=p.face
	colors(p.id)
	var mode=p.act
	var t=p.t
	var down=mode=="DOWN"
	var limp=mode in ["HURT","STAGGER","CRACK"]
	blink=limp and t<5
	var walk=mode=="WALK"
	var bob=roundi(1.75*sin(k*.16+.6*p.id))
	var reach=0
	var lean=0
	var wind=false
	var guard=mode=="COVER"
	var catch_it=guard and p.perfect and t<=5
	var arm=28
	var hand=-42
	var theta=-.58
	var open=false
	if mode=="TIP":
		lean=-5 if t<6 else 9
		arm=13 if t<6 else 42
		hand=-49
		theta=-.07
		wind=t<6
		if t>=12:arm=42-(t-12)*2
	elif mode=="ARC":
		wind=t<18
		lean=-7 if wind else 10
		arm=5 if wind else 43
		hand=-73 if wind else -43
		theta=(-1.91+t*.012) if wind else clampf(-.32+.042*(t-19),-.65,.49)
		reach=23
		if t>28:
			arm=43-(t-28)
			theta-=.063*(t-28)
	elif guard:
		lean=-6
		hand=-43
		arm=12
		theta=.025
		open=true
	elif mode=="FLOOD":
		wind=t<10
		arm=13 if wind else 41
		lean=-7 if wind else 14
		theta=0
		open=true
		for j in 5:
			line(-37-j*6,-24-6*j,arm+69+j*4,-30-j*5,glow if j%2==0 else PAPER,2)
			jewel(-27-j*7,-26-j*6,3,PAPER)
	elif limp:
		lean=-14
		arm=13
		hand=-23
		theta=.81
		bob+=7
	if down:
		line(-31,-11,12,-11,NIGHT,24)
		line(-25,-11,9,-11,coat,16)
		line(-20,-16,17,-15,crest,3)
		mask(-37,-16)
		line(4,-4,44,-5,NIGHT,11)
		canopy(30,-5,.025,false,-9)
		return
	if mode=="ARC" and t>=17 and t<27:
		var aim=Vector2(fpos.x+facing*12,fpos.y-36)
		var a=-1.77 if facing>0 else PI-.32
		var b=.32 if facing>0 else PI+1.77
		arch(aim.x,aim.y,101,83,a,b,glow,4)
		arch(aim.x,aim.y,97,78,a+.23,b-.19,PAPER,2)
	var cycle=sin(k*.49) if walk else 0.
	var kick=roundi(cycle*13)
	var air=p.y>0
	var u=lean+bob
	# Wind tails embroidered with two crossing ribbons.
	for n in 2:
		var last=Vector2(-6+lean,-57+bob)
		for j in 9:
			var next=Vector2(-9+lean-6*j-n*j,-60+sin(j*.78-k*.13+n*.7)*4+4*n+1.4*j)
			line(last.x,last.y,next.x,next.y,hem if n else coat,6-n)
			if not n:line(last.x,last.y-2,next.x,next.y-2,glow,1)
			last=next
		jewel(last.x,last.y,2,crest)
	boot(-22+kick,-9 if air else mini(0,kick),-16,-17 if not air else -25)
	boot(20-kick,-6 if air else mini(0,-kick),14+int(lean*.3),-19 if not air else -36)
	sleeve(lean-7,-52+bob,lean-24,-46+bob,lean-20,-33+bob)
	for j in 39:
		var w=10+int(absf(j-15)*.45)
		var mid=int(lean*(1.-j/39.))-4
		stripe(mid-w-2,-62+j+bob,w*2+4,2,NIGHT)
		stripe(mid-w,-62+j+bob,w*2,1,coat if j<24 else hem)
		stripe(mid-w,-62+j+bob,int(w*.71),1,hem if j<24 else cloth)
		stripe(mid+w-3,-62+j+bob,2,1,glow)
	line(lean-7,-58+bob,6,-40+bob,cloth,5)
	line(lean+6,-58+bob,-5,-39+bob,crest,3)
	stripe(-17,-39+bob,29,7,NIGHT)
	stripe(-17,-37+bob,29,3,crest)
	jewel(3,-36+bob,4,glow)
	jewel(3,-36+bob,2,NIGHT)
	for q in range(-12,14,6):stripe(q,-29+bob,2,4,glow if q%4 else crest)
	mask(lean,-76+bob)
	line(lean-13,-60+bob,lean+12,-61+bob,NIGHT,8)
	line(lean-13,-62+bob,lean+12,-63+bob,coat,5)
	line(lean-10,-64+bob,lean+10,-65+bob,glow,2)
	jewel(lean-13,-60+bob,5,crest)
	canopy(arm,hand+bob,theta,open,reach,catch_it or mode=="FLOOD")
	sleeve(lean+4,-55+bob,arm-10,hand+8+bob,arm,hand+bob)
	if wind:
		var tone=YOLK if mode=="ARC" else glow
		for side in [-1,1]:
			line(lean+side*7,-109+bob,lean+side*11,-112+bob,tone,2)
		jewel(lean,-110+bob,6,NIGHT)
		jewel(lean,-110+bob,4,tone)
		stripe(lean,-112+bob,1,4,NIGHT)
	if limp:
		for i in 3:jewel(lean-17+i*13,-107+int(sin(i*3.5+k*.2)*4),2,crest)
