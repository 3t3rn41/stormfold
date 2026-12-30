extends RefCounted
# In-house sign alphabet with a second, faceted display weight for the bridge.
const TYPE={
	"0":"0E11131519110E","1":"040C040404040E","2":"0E11010204081F","3":"1E01010E01011E","4":"02060A121F0202","5":"1F10101E01011E","6":"0E10101E11110E","7":"1F010204080808","8":"0E11110E11110E","9":"0E11110F01010E",
	"A":"0E11111F111111","B":"1E11111E11111E","C":"0F10101010100F","D":"1E11111111111E","E":"1F10101E10101F","F":"1F10101E101010","G":"0F10101311110E","H":"1111111F111111","I":"0E04040404040E","J":"0702020212120C","K":"11121418141211","L":"1010101010101F","M":"111B1515111111","N":"11191915131311","O":"0E11111111110E","P":"1E11111E101010","Q":"0E11111115120D","R":"1E11111E141211","S":"0F10100E01011E","T":"1F040404040404","U":"1111111111110E","V":"11111111110A04","W":"1111111515150A","X":"11110A040A1111","Y":"11110A04040404","Z":"1F01020408101F",
	"-":"0000001F000000",".":"00000000000606",":":"00060600060600","/":"01010204081010","+":"0004041F040400","<":"01020408040201",">":"10080402040810","!":"04040404040004","%":"19190204081313","?":"0E110102040004","=":"00001F001F0000","[":"0E08080808080E","]":"0E02020202020E"," ":"00000000000000"}
const NIGHT=Color("0e132d")
const INK=Color("141731")
const SHADOW=Color("272343")
const PAPER=Color("fff6d8")
const WHITE=Color("fffff6")
const MIST=Color("9db8cd")
const PINE=Color("27475d")
const AQUA=Color("69f3ec")
const JADE=Color("20aeaf")
const OCEAN=Color("166685")
const PEACH=Color("ffb07a")
const PINK=Color("ff6679")
const BERRY=Color("c13e64")
const YOLK=Color("ffd575")
var board:Image
var printset={}
var stamps={}
func _init():
	for glyph in TYPE:
		var points=[]
		for k in 7:
			var bits=TYPE[glyph].substr(2*k,2).hex_to_int()
			for ix in 5:
				if bits&(16>>ix):points.append(Vector2i(ix,k))
		printset[glyph]=points

func blank():
	board=Image.create(640,360,false,Image.FORMAT_RGBA8)
	board.fill(NIGHT)

func box(x:float,y:float,w:float,h:float,c:Color) -> void:
	if w<=0 or h<=0 or x+w<=0 or y+h<=0 or x>=640 or y>=360:return
	board.fill_rect(Rect2i(roundi(x),roundi(y),roundi(w),roundi(h)),c)

func dot(x:float,y:float,c:Color) -> void:
	if x>=0 and x<board.get_width() and y>=0 and y<board.get_height():board.set_pixel(x,y,c)

func pen(x:float,y:float,x2:float,y2:float,c:Color,w:int=1) -> void:
	var a:=roundi(x)
	var b:=roundi(y)
	var dx:=roundi(x2)-a
	var dy:=roundi(y2)-b
	if dx==0 or dy==0:
		box(a+mini(0,dx)-(w>>1),b+mini(0,dy)-(w>>1),absi(dx)+w,absi(dy)+w,c)
		return
	var n:=maxi(1,maxi(absi(dx),absi(dy)))
	var sx:=dx/float(n)
	var sy:=dy/float(n)
	if w==1:
		var W:=board.get_width()
		var H:=board.get_height()
		for i in n+1:
			var u:=a+roundi(sx*i)
			var v:=b+roundi(sy*i)
			if u>=0 and v>=0 and u<W and v<H:board.set_pixel(u,v,c)
	else:
		var u:=a-(w>>1)
		var v:=b-(w>>1)
		for i in n+1:
			board.fill_rect(Rect2i(u+roundi(sx*i),v+roundi(sy*i),w,w),c)

func oval(x:float,y:float,rx:float,ry:float,c:Color) -> void:
	var h:=maxi(1,roundi(ry))
	for k in range(-h,h+1):
		var half:=roundi(rx*sqrt(maxf(0.,1.-float(k*k)/(h*h))))
		box(x-half,y+k,half*2+1,1,c)

func disk(x:float,y:float,r:float,c:Color) -> void:
	oval(x,y,r,r,c)

func bit(x:float,y:float,r:int,c:Color) -> void:
	for j in range(-r,r+1):
		var p:=r-absi(j)
		box(x-p,y+j,p*2+1,1,c)

func tri(x,y,w,h,c):
	for i in absi(h):
		var a=roundi(float(w)*i/absi(h))
		box(x-a,y+signi(h)*i,a*2+1,1,c)

func rangebar(x,y,w,h,c,shift=3):
	box(x+shift,y,w-shift*2,h,c)
	box(x,y+shift,w,h-shift*2,c)
	for i in shift:
		box(x+shift-i,y+i,w-2*(shift-i),1,c)
		box(x+shift-i,y+h-1-i,w-2*(shift-i),1,c)

func msg(x,y,val,c=PAPER,size=1,align=0,gap=1):
	var ln=str(val).to_upper()
	var advance=(5+gap)*size
	x=roundi(x-(ln.length()*advance-gap*size)*align*.5)
	y=roundi(y)
	var key=[ln,c,size,gap]
	var img=stamps.get(key)
	if img==null:
		if ln.is_empty():return
		img=Image.create(ln.length()*advance,7*size,false,Image.FORMAT_RGBA8)
		img.fill(Color.TRANSPARENT)
		var cursor=0
		for ch in ln:
			for pt in printset.get(ch,printset["?"]):
				if size==1:img.set_pixel(cursor+pt.x,pt.y,c)
				else:img.fill_rect(Rect2i(cursor+pt.x*size,pt.y*size,size,size),c)
			cursor+=advance
		if stamps.size()>=420:stamps.erase(stamps.keys()[0])
		stamps[key]=img
	board.blit_rect_mask(img,img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(x,y))

func title(x,y,val,s,col,sub,skew=1):
	var count=val.length()
	x-=roundi((count*6*s-s)*.5)
	for line in [2,1,0]:
		var origin=x
		for ch in val:
			for p in printset[ch]:
				var offset=int((6-p.y)*s*.31)*skew
				var l=origin+p.x*s+offset
				var t=y+p.y*s
				if line==2:box(l-2,t+1,s+5,s+6,NIGHT)
				elif line==1:box(l,t+3,s+1,s+1,sub)
				else:
					box(l,t,s+1,s+1,col)
					if p.y>4:box(l,t+1,s+1,s,col.lerp(sub,.26))
			origin+=6*s

func patch(x,y,w,h,col,active=false):
	rangebar(x+1,y+3,w,h,Color("080f29"),5)
	rangebar(x,y,w,h,col if active else PINE,5)
	rangebar(x+1,y+1,w-2,h-2,INK if not active else Color("233459"),4)
	if active:box(x+8,y+h-2,w-16,2,col)

func drop(x,y,r,c):
	tri(x,y-r-3,r,r+4,c)
	disk(x,y,r,c)
	dot(x-1,y-2,WHITE)

func star(x,y,w,col):
	pen(x-w,y,x+w,y,col)
	pen(x,y-w,x,y+w,col)
	bit(x,y,maxi(1,w>>2),col)

func arch(x,y,w,h,ang1,ang2,c,thick=2):
	var n=int(absf(ang2-ang1)*maxf(w,h)*.91)+1
	for i in n+1:
		var a=lerpf(ang1,ang2,i/float(n))
		box(x+cos(a)*w-thick*.5,y+sin(a)*h-thick*.5,thick,thick,c)
