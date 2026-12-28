extends "res://starter/nib.gd"
var still={}
const ROSE=Color("f4a083")
const LATE=Color("914567")
const LAGOON=Color("22627b")
func roof(x,y,w,c,a):
	for j in w+1:
		var h=roundi((1.-pow(1.-j/float(w),1.52))*w*.32+(j/float(w))**8*w*.13)
		for dir in [-1,1]:
			var xx=x+j*dir
			box(xx,y+h,1,maxi(1,int(w*.49)-h),c)
			box(xx,y+h,1,2,a)
			if j%6==0:box(xx,y+h+2,1,3,c.lerp(a,.36))
	for i in range(-w,w+1,6):box(x+i,y+int(w*.47),4,2,c)

func shrine(x,y,w,n,near):
	var base=Color("171f42") if near else Color("59436e")
	var tile=Color("433b61") if near else Color("985574")
	var wall=Color("402a51") if near else Color("745072")
	var lights=PEACH if near else ROSE
	pen(x,y-int(w*.6),x,y+4,base,2)
	for t in [3,7,11]:bit(x,y-t,2,base)
	for level in n:
		var r=w+level*3
		box(x-int(r*.6),y+int(r*.27),int(1.2*r),r,wall)
		roof(x,y,r,base,tile)
		y+=int(r*.5)
		for k in range(-int(r*.5),int(r*.5),5):
			if posmod(k+3*level,4)!=0:box(x+k,y+2,3,int(r*.16),lights)
			box(x+k-1,y,1,int(r*.34),base)
		y+=int(r*.255)
		box(x-int(r*.71),y-1,int(r*1.43),2,base)
		y+=3
	box(x-int(w*.8),y-2,int(1.6*w),maxi(1,273-y),base)

func cloud(x,y,w,col):
	for j in 8:
		var h=2+posmod(j*7+int(x),6)
		box(x+j*int(w/10.0),y-h,int(w*.24)+int(j*1.5),h,col)
	box(x-int(w*.21),y,w+16,1,col)
	box(x+9,y+2,int(w*.52),1,col)

func lantern(x,y,s):
	box(x-1,y-15*s,2,18*s,NIGHT)
	oval(x,y,6*s,8*s,BERRY)
	box(x-4*s,y-6*s,8*s,12*s,PINK)
	box(x-3*s,y-6*s,5*s,12*s,PEACH)
	box(x-2*s,y-5*s,2*s,8*s,YOLK)
	box(x-4*s,y-8*s,8*s,2*s,NIGHT)
	box(x-4*s,y+6*s,8*s,2*s,NIGHT)
	box(x-1,y+8*s,2,6*s,PINK)
	for j in [-4,0,4]:box(x-4*s,y+j*s,8*s,1,BERRY)
	bit(x,y+1,s,NIGHT)

func world(lesson=false):
	if still.has(lesson):
		board=still[lesson].duplicate()
		return
	blank()
	var zenith=Color("19204a") if not lesson else Color("092e4d")
	var dawn=Color("f6757c") if not lesson else Color("eeac78")
	for y in 240:
		var q=smoothstep(0.,212.,float(y))
		box(0,y,640,1,zenith.lerp(dawn,q).lerp(Color("604c8d"),.23*sin(q*PI)))
	for i in 108:
		var x=posmod(i*261+11,640)
		var y=posmod(i*i*37+7*i+96,178)
		dot(x,y,ROSE if i%6==0 else Color("8583aa"))
		if i%24==0:star(x,y,2,PAPER)
	for i in range(86,54,-1):
		var tint=1.-(i-55)/32.
		disk(323,127,i,Color("8a5684").lerp(Color("ff9381"),tint))
	disk(323,127,56,YOLK)
	disk(323,126,54,Color("ffe7ad"))
	disk(323,126,50,Color("fff1bf"))
	for k in 8:
		var r=posmod(k*13,22)
		box(268+r,145+k*5,110-r*2,2,Color("ffd398"))
	cloud(211,106,72,Color("af6787"))
	cloud(359,87,101,Color("85537c"))
	cloud(51,121,92,Color("885174"))
	cloud(361,155,99,Color("e87f82"))
	cloud(195,139,121,Color("f19586"))
	for side in [-1,1]:
		for i in 15:
			var x=320+side*(79+i*21)
			var h=174-abs(i)*3+int(9*cos(i*4.))
			var c=Color("875179")
			box(x-11,h,25,100,c)
			roof(x,h-6,19,c,Color("c87286"))
	shrine(225,128,16,5,false)
	shrine(406,143,14,4,false)
	shrine(478,80,28,5,false)
	shrine(151,105,26,5,false)
	for i in 29:
		var x=i*25-24
		var h=196+int(12*cos(i*3.23))-int(absf(x-320)*.095)
		box(x-18,h,35,95,Color("35345a"))
		for j in 7:
			box(x-12+j*4,h+7,2,6,LATE if j%3 else PEACH)
		roof(x,h-9,23,Color("2a2c52"),Color("785074"))
	shrine(60,71,34,5,true)
	shrine(588,103,32,4,true)
	for i in 9:
		var x=52+i*70
		box(x-4,218,9,55,NIGHT)
		box(x-3,220,2,45,LAGOON)
		box(x-8,217,17,4,NIGHT)
		box(x-6,215,13,3,Color("594573"))
		bit(x,211,5,NIGHT)
		box(x,208,1,4,PEACH)
		for j in 4:
			pen(x+2+j*16,253,x+10+j*16,241,PINE,2)
			pen(x+10+j*16,241,x+18+j*16,253,PINE,2)
	box(0,224,640,9,NIGHT)
	box(0,224,640,2,LAGOON)
	box(0,230,640,1,LATE)
	box(0,253,640,4,NIGHT)
	for j in 44:box(15*j,257,2,13,PINE)
	for side in [-1,1]:
		var x=22 if side==1 else 617
		box(x-12,0,25,281,NIGHT)
		box(x-9,0,4,270,SHADOW)
		box(x+9*side,0,2,270,LATE)
		for y in [52,56,81,222,230,244]:box(x-15,y,31,3,BERRY if y in [81,222]else SHADOW)
		pen(x,158,x+61*side,85,NIGHT,9)
		pen(x+4*side,158,x+65*side,85,SHADOW,3)
		for i in range(127):
			var dx=absf(i-65)
			var row=int(44+27*sqrt(maxf(0.,1.-dx*dx/(66.*66.))))
			box(x+i*side,0,1,row,NIGHT)
			box(x+i*side,row-1,1,2,BERRY)
			if i%9<6:box(x+i*side,row+2,1,5,SHADOW)
		box(x-(6 if side>0 else 101),80,108,8,NIGHT)
		box(x-(6 if side>0 else 101),87,108,2,BERRY)
		lantern(x+38*side,128,2)
		lantern(x+88*side,105,1)
	for y in range(269,326):
		box(0,y,640,1,Color("34517a").lerp(NIGHT,float(y-269)/57.))
	for x in range(-12,670,35):
		pen(x,269,x+int((x-320)*.134),314,Color("182549"),2)
	for i in 140:
		var x=(i*i*13+5*i+33)%650-7
		var y=270+posmod(i*29,38)
		box(x,y,2+i%14,1,Color("6b7ca0") if i%5 else PINK)
	for j in range(26):
		var nx=286+int(28*sin(j*3.75))
		box(nx,269+j,25+(j*49)%68,1,Color("ab7787") if j%2==1 else Color("ddb18a"))
	for xy in [[268,2,Color("a3c5d6")],[270,1,NIGHT],[280,2,PINE],[296,2,NIGHT],[310,51,NIGHT]]:box(0,xy[0],640,xy[1],xy[2])
	still[lesson]=board.duplicate()

func weather(k):
	for i in 113:
		var x=posmod(i*199+int(i*i*1.3)-k*(1+i%3),680)-26
		var y=posmod(i*i*197+23*i+k*(4+2*(i%3)),324)-17
		if y>260:
			if i%7==0:oval(x,y,4,1,Color("8aa9c2"))
			continue
		var color=Color("868fb4") if i%4 else Color("6582a7")
		if x>253 and x<390 and y<196:color=Color("f1b192")
		pen(x,y,x-2,y+5+i%6,color)
	for i in 16:
		var x=posmod(90+i*43-k,670)-15
		var y=204+int(44*cos(k*.023+i))+(k+i)%15
		bit(x,y,1,PINK if i%2 else PEACH)
		box(x-2,y,2,1,BERRY)
	for i in 15:
		var x=posmod(i*i*65+38,640)
		var y=271+posmod(i*19,36)
		var row=posmod(k+11*i,34)
		if row<10:box(x-(row>>1),y,row+1,1,MIST)
		if row in [0,1,2]:dot(x-1,y-2,AQUA)
