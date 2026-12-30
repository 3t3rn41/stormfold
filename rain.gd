extends Node
# Nine short, aperiodic sound effects. Each is a filtered noise transient.
var voices=[]
var bank={}
var muted=false
var cursor=0
func _ready():
	if DisplayServer.get_name()=="headless":return
	for i in 4:
		var sound=AudioStreamPlayer.new()
		sound.volume_db=-9
		add_child(sound)
		voices.append(sound)
	for k in ["ARC","TIP","FLOOD","HIT","CATCH","COVER","BREAK","HOP","GO"]:
		bank[k]=grain(k)

func grain(k):
	var p={"ARC":[.26,.28,2],"TIP":[.12,.41,1],"FLOOD":[.36,.14,4],"HIT":[.15,.085,0],
		"CATCH":[.19,.67,3],"COVER":[.11,.15,2],"BREAK":[.29,.37,5],"HOP":[.13,.22,1],"GO":[.087,.32,0]}[k]
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=24000
	var n=roundi(p[0]*stream.mix_rate)
	var buffer=PackedByteArray()
	buffer.resize(n*2)
	var roll=RandomNumberGenerator.new()
	roll.seed=331+n
	var a=0.0
	var b=0.0
	for j in n:
		var t=j/float(n)
		var env=(1.-t)**2*minf(1.,t*110.)
		if k in ["FLOOD","ARC","HOP"]:env=4.*t*(1.-t)*(1.-.4*t)
		if p[2]>0:env*=1.-.65*fposmod(t*p[2],1.)
		var white=roll.randf_range(-1.,1.)
		a=lerpf(a,white,p[1]*(1.-t*.65))
		b=lerpf(b,a,.12)
		var v=(a-b*.65) if k in ["CATCH","BREAK","TIP","GO"] else b*2.6
		buffer.encode_s16(j*2,int(29600*clampf(v*env,-1.,1.)))
	stream.data=buffer
	return stream

func fire(k):
	if muted or voices.is_empty() or not bank.has(k):return
	var voice=voices[cursor]
	cursor=(cursor+1)%voices.size()
	voice.stream=bank[k]
	voice.play()

func silence():
	for voice in voices:voice.stop()
