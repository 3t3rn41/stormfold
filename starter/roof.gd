extends "res://starter/nib.gd"
# The skyline is cached at native resolution. Wet reflections and rain run on live time.
var still={}
const ROSE=Color("ee997b")
const LATE=Color("885068")
const LAGOON=Color("28667a")
const SLATE=Color("17243e")
const EAVES=Color("303855")
const TILE=Color("435372")
const NIGHT_BLUE=Color("233854")
const SPICE=Color("b6685d")
const PANE=Color("f8b97b")
const VERMILION=Color("963750")
const SMOKE=Color("888aa4")
const IVY=Color("2c4a5e")

func seedling(i):
	return posmod(int(i*577+i*i*13+241),997)
func aura(x,y,r,c,a):
	for row in range(maxi(0,y-r),mini(359,y+r)):
		for col in range(maxi(0,x-r),mini(639,x+r)):
			var q=((row-y)*(row-y)+(col-x)*(col-x))/float(r*r)
			if q<1:
				var old=board.get_pixel(col,row)
				dot(col,row,old.lerp(c,a*(1.-q)*(1.-q)))

func tiles(x,y,w,body,edge,rim):
	for n in range(-w,w+1):
		var f=absf(n)/w
		var h=roundi((.05+.32*sqrt(f)-.196*pow(f,6.2))*w)
		var e=roundi((.43-.154*pow(f,3.9))*w)
		box(x+n,y+h,1,maxi(1,e-h+1),body if n%4 else body.lerp(edge,.36))
		box(x+n,y+h,1,1,edge)
		box(x+n,y+e,1,2,NIGHT)
		if n%3!=1:dot(x+n,y+e-1,rim)
	for sign_ in [-1,1]:
		pen(x+w*sign_,y+int(w*.2),x+(w+3)*sign_,y+int(w*.15)-2,body,2)
		dot(x+(w+3)*sign_,y+int(w*.15)-3,edge)
	bit(x,y,2,body)
	dot(x,y-2,rim)

func pagoda(x,y,w,floors,depth):
	var body=[Color("566586"),Color("303955"),Color("141e36")][depth]
	var roof=[Color("495a7c"),Color("1f314e"),NIGHT][depth]
	var edge=[Color("93829a"),Color("716783"),Color("695470")][depth]
	var amber=[Color("c58d88"),Color("efac7a"),Color("ffc07a")][depth]
	var wall=body.lerp(Color("92606b"),.21)
	pen(x,y-int(.5*w),x,y+1,roof,2)
	for j in 3:bit(x,y-j*4,2,edge if j==1 else roof)
	dot(x,y-int(.5*w)-1,PANE)
	for level in floors:
		var a=w+level*3
		var h=int(a*.43)
		var size=int(a*.68)
		box(x-size,y+h-9,size*2+1,h+11,wall)
		tiles(x,y,a,roof,edge,Color("ae7a78") if depth>0 else edge)
		y+=h
		for n in range(-size+3,size,6):
			var lit=seedling(n+level*17+x)%10
			box(x+n-1,y+1,1,int(a*.28)+1,roof)
			if lit>=4:
				box(x+n,y+3,3,int(a*.16)+1,amber if lit>6 else SPICE)
				if lit>=7:box(x+n+1,y+3,1,int(a*.14),PAPER if depth>0 else PANE)
			box(x+n-2,y+1,4,2,roof)
		pen(x-size-2,y+int(a*.26),x+size+2,y+int(a*.26),roof,2)
		box(x-size-3,y+int(a*.26)-2,size*2+6,1,edge)
		y+=int(a*.32)
	box(x-sizeof(w),y,2*sizeof(w),maxi(1,255-y),body)

func sizeof(w):
	return int(w*.76)

func lantern(x,y,s):
	var r=6*s
	var height=8*s
	pen(x,85,x,y-height,NIGHT,2)
	pen(x-1,89,x-1,y-height,SPICE)
	aura(x,y,r*3,Color("f78952"),.48)
	oval(x,y,r+1,height+1,NIGHT)
	oval(x,y,r,height,VERMILION)
	oval(x,y,r-2,height-1,PINK)
	oval(x-1,y,r-3,height-1,PEACH)
	oval(x-1,y-1,maxi(1,r-6),height-3,YOLK)
	for n in [-3,-2,-1,0,1,2,3]:
		var width=int(sqrt(1.-n*n/16.)*r)
		box(x-width,y+n*s*2,width*2,1,Color("d65746"))
	for n in [-1,1]:
		var u=y+n*height
		box(x-4*s,u-1,8*s,3,NIGHT)
		box(x-3*s,u,6*s,1,ROSE)
	bit(x,y,3*s,VERMILION)
	bit(x,y,2*s,YOLK)
	bit(x,y,s,NIGHT)
	pen(x,y+height+2,x,y+height+5*s,VERMILION,2)
	bit(x,y+height+6*s,2,YOLK)
	for j in [-1,0,1]:pen(x+j,y+height+6*s+2,x+j,y+height+8*s+(2 if j==0 else 0),PINK if j==0 else VERMILION)

func horizon(lesson):
	var sky=[Color("07172e"),Color("254c70"),Color("8e778a"),Color("ea9273")]
	if lesson:sky=[Color("071f3c"),Color("275e76"),Color("8194a5"),Color("efad77")]
	for y in 266:
		var u=clampf(y/68.-.26,0.,2.99)
		box(0,y,640,1,sky[int(u)].lerp(sky[int(u)+1],smoothstep(0.,1.,fposmod(u,1.))))
	for i in 156:
		var x=seedling(i)%640
		var y=seedling(160+i)%144
		dot(x,y,SMOKE)
		if i%29==0:star(x,y,1,PAPER)
	aura(320,132,110,Color("ffd888"),.57)
	disk(320,130,47,Color("f5b780"))
	for j in range(-46,47):
		var width=int(sqrt(46*46-j*j))
		var c=Color("fff7d2").lerp(Color("ffc98e"),smoothstep(-35.,38.,j))
		box(320-width,130+j,1+2*width,1,c)
		if j%11==3 or j%17==0:box(320-width+6,130+j,posmod(j*43,15)+3,1,Color("ffebbc"))
	# Wind-torn bands of silver cloud cut the lower half of the halo.
	for i in 32:
		var x=seedling(i*7)%640
		var y=70+(seedling(2*i+17)%85)
		var w=seedling(i*11+3)%58+22
		var c=Color("324f73").lerp(Color("c28382"),(y-70)/85.)
		if abs(x-320)<76 and y<141:continue
		for j in 4:
			var begin=x-2*(seedling(j+3*i)%12)
			box(begin,y+j*2,w+int(12*sin(j)),1+j%2,c)
		box(x-23,y+7,w+12,1,c.lerp(ROSE,.6))
	for j in 3:
		for x in 640:
			var n=x+41*j
			var y=roundi(177+j*12.-.18*absf(x-320)+6*sin(n*.057)+3*cos(n*.129)+1.3*sin(.51*n)+.85*cos(n*4.41))
			var c=[Color("746c85"),Color("4c5775"),Color("2d405e")][j]
			box(x,y,1,247-y,c)
			if j==0 and x%3:dot(x,y-1,Color("d7917e"))
	for n in 19:
		var x=13+n*35
		var y=186+seedling(n)%21
		var w=17+seedling(n+2)%14
		box(x-w,y,w*2,62,Color("464760"))
		for j in range(-w+4,w-1,6):
			box(x+j,y+7,3,5,ROSE if seedling(j+x)%5<=1 else TILE)
		tiles(x,y-7,w,NIGHT_BLUE,TILE,LATE)
	pagoda(220,137,13,4,0)
	pagoda(409,143,13,4,0)
	pagoda(130,102,25,5,1)
	pagoda(506,97,25,5,1)
	for j in 18:
		var w=seedling(j*3)%16+24
		var x=j*38-12
		var y=207+seedling(j*7)%12-roundi(absf(x-320)*.094)
		box(x-w,y+5,2*w,79,SLATE)
		for h in range(-w+3,w,6):
			var v=seedling(h+j*3+x)%13
			box(x+h,y+17,3,7,PANE if v>10 else SPICE if v>8 else NIGHT_BLUE)
			box(x+h,y+20,3,1,SLATE)
		tiles(x,y,w,INK,TILE,LATE)
	pagoda(44,132,30,4,2)
	pagoda(606,131,31,4,2)
	for i in 7:
		var x=242+seedling(i)%125
		var y=112+seedling(i*3+3)%31
		pen(x-4,y-2,x,y,SLATE)
		pen(x,y,x+3,y-3,SLATE)

func bridge():
	for j in 12:
		var x=j*60-6
		box(x-4,232,9,38,NIGHT)
		box(x-2,233,3,35,NIGHT_BLUE)
		for i in range(1,7):
			var u=x+9*i-1
			pen(u,248,u+4,255,IVY,2)
			pen(u+4,255,u+9,248,IVY,2)
			box(u,239,2,30,NIGHT)
		box(x-7,231,15,4,NIGHT)
		box(x-6,231,12,1,LATE)
		bit(x,228,5,NIGHT)
		bit(x,227,3,NIGHT_BLUE)
		dot(x,225,ROSE)
	for y in [236,258]:
		box(0,y,640,7,NIGHT)
		box(0,y,640,1,TILE)
		box(0,y+2,640,1,Color("462740"))
	for side in [-1,1]:
		var x=17 if side==1 else 622
		box(x-14,0,29,279,NIGHT)
		box(x-8,0,12,269,Color("39243c"))
		box(x-side*6,0,3,269,Color("60283f"))
		box(x+8*side,0,2,269,Color("823a54"))
		for h in [72,75,167,172,227,255]:
			box(x-16,h,33,3,INK)
			box(x-14,h,30,1,SPICE if h in [72,172] else LATE)
			bit(x,h+1,2,ROSE)
		pen(x,147,x+60*side,82,NIGHT,9)
		pen(x+5*side,146,x+64*side,82,EAVES,3)
		for j in 6:bit(x+side*(6+j*9),141-j*10,2,SPICE)
		var b=x if side>0 else x-121
		box(b,82,122,7,NIGHT)
		box(b,86,122,2,VERMILION)
		for i in range(138):
			var z=x+i*side
			var y=roundi(47.+29.*sqrt(maxf(0.,1.-pow((i-65)/73.,2))))
			box(z,0,1,y,NIGHT)
			box(z,y,1,2,LATE)
			if i%8<5:box(z,y+2,1,5,SHADOW)
			if i%8==3:dot(z,y+3,SPICE)
		lantern(x+44*side,124,2)
		lantern(x+93*side,108,1)
		for j in 20:
			var u=seedling(j)%63
			var a=x+u*side
			var bough=89+seedling(j*9)%23
			pen(a,82,a+side*4,bough,IVY)
			for i in 3:
				var yy=bough-i*5
				pen(a+2*side,yy,a+side*(5+i),yy+3,IVY if i%2 else TILE,2)
	for y in range(267,316):
		box(0,y,640,1,Color("365570").lerp(NIGHT,float(y-264)/52.))
	for j in range(-28,660,48):
		pen(j,267,roundi(j+(j-320)*.13),315,NIGHT,2)
		pen(j+2,267,2+roundi(j+(j-320)*.13),315,PINE)
	for x in [61,110,320,529,578]:
		var z=65 if x==320 else (18 if x==110 or x==529 else 31)
		for j in 44:
			var a=seedling(j*(x%17)+13)%z
			var b=seedling(7*j+x)%z
			var color=Color("eeaf83") if x==320 else Color("df7469")
			box(x-a+int(4*sin(j)),267+j,a+b,1,color.lerp(NIGHT_BLUE,.3+.58*(seedling(j+x)%53)/53.))
	for j in 260:
		var x=seedling(j*3)%642-3
		var y=268+seedling(j*7+1)%45
		box(x,y,2+seedling(j)%23,1,SLATE if j%4 else TILE)
	for y in [267,280,296,312]:
		box(0,y,640,1,NIGHT)
		for j in 19:
			var c=seedling(j+y)%640
			box(c,y+1,3+seedling(j)%22,1,TILE if j%3 else LATE)
	box(0,314,640,46,NIGHT)

func world(lesson=false):
	if not still.has(lesson):
		blank()
		horizon(lesson)
		bridge()
		still[lesson]=board.duplicate()
	board=still[lesson].duplicate()

func weather(k):
	for i in 126:
		var x=posmod(i*187+int(i*i*1.3)-k*(1+i%3),680)-26
		var y=posmod(i*i*197+23*i+k*(4+2*(i%3)),324)-17
		if y>267:continue
		var c=SMOKE if i%4 else TILE
		if x>269 and x<370 and y<178:c=ROSE
		pen(x,y,x-2,y+5+i%6,c)
	for i in 17:
		var x=posmod(90+i*43-k,670)-15
		var y=193+int(38*cos(k*.023+i))+(k+i)%23
		bit(x,y,1,ROSE if i%2 else SPICE)
		box(x-2,y,2,1,VERMILION)
	for j in 22:
		var x=posmod(j*j*65+91*j+38,640)
		var y=269+posmod(j*19,40)
		var f=posmod(k+11*j,32)
		if f<12:
			var tint=MIST if f<6 else TILE
			box(x-(f>>1),y,f+1,1,tint)
			if f>4:box(x-(f>>1),y+2,f-2,1,LATE)
			elif f<3:dot(x-1,y-2,AQUA)
	for n in 16:
		var side=1 if n%2 else -1
		var x=23 if side==1 else 618
		var row=posmod(k+n*14,43)
		if row<30:pen(x+side*(10+n*7),91+row*5,x+side*(9+n*7),93+row*5,MIST)
