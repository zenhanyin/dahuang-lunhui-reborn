extends RefCounted

var mix
var last=[]
var step_index:=0
var moving:=false
var peak:=0.0

func setup():
	var script=FileAccess.get_file_as_string("res://sound.js")
	var bank=FileAccess.get_file_as_string("res://audio.bin")
	JavaScriptBridge.eval(script+"("+bank+");void 0",true)
	mix=JavaScriptBridge.get_interface("soundscape")

func sound(id,volume=1.,pan=0.):
	if mix!=null and volume>.001:mix.one(id,volume,pan)

func quiet():
	if moving and mix!=null:mix.quiet()
	moving=false

func at_dial(p):
	return Vector2(p.x,p.z).distance_to(Vector2(18,-12))<=3.4 and p.y>=1.48

const Trail=preload("res://trail.gd")
var previous_flight:=0.
var steps:=0
var zone:=-1
var wait_call:=0.
var gap:=0.
var answer:=-1.
var calls:=0
var last_perch:=-1
var wind_clock:=0.
var next_brush:=0.
const POINTS=[Vector2(3.8,7.2),Vector2(8.6,-.36),Vector2(8.,-8.5),Vector2(9.58,-17.51),Vector2(14.06,-20.97)]
const TYPE=["finch","tail","white","white","young"]

func update(p,woods,talking,paused,crowd,cut):
	if mix==null:return
	var mouth=Vector2(p.x,p.z).distance_to(Vector2(31,-4.5))
	var edge=clampf(.68-mouth/13.,0.,.68)
	var river=0.
	var wind=edge
	var theme=1.
	if woods:
		var depth=-p.z
		var canopy=smoothstep(6.3,12.6,depth)
		var shade=smoothstep(21.7,27.5,depth)
		edge=clampf(.68+(p.x+1)*.045+(9-p.z)*.05,.68,1.)
		var d=absf(p.z-Trail.creek(p.x))
		# A brighter close stream, never a splash on dry feet.
		river=(1.-smoothstep(.8,8.1,d))*(.81+.27*(1.-smoothstep(.25,1.8,d)))
		wind=(.92-.29*canopy-.33*shade)*(.92+.08*sin(wind_clock*.29))
		theme=1.-.28*canopy-.27*shade
	var near=not woods and not talking and not cut and at_dial(p)
	var city=0. if woods or not crowd else 1.-smoothstep(2.,13.,Vector2(p.x,p.z).distance_to(Vector2(19,2)))
	var state=[edge,river,wind,city,talking,paused,near,theme]
	if state!=last:
		mix.update(edge,river,wind,city,talking,paused,near,theme)
		last=state

func local_sound(key,p,point,amount,reach):
	var delta=point-p
	sound(key,amount*(1.-smoothstep(1.1,reach,delta.length())),clampf(delta.x*.117,-.61,.61))

# Tick only during active play. The flock clock survives map changes.
func grove(pos,flight,dt):
	var p=Vector2(pos.x,pos.z)
	wind_clock+=dt
	gap=maxf(0.,gap-dt)
	next_brush=maxf(0.,next_brush-dt)
	if flight>previous_flight:
		for cue in [[.001,"grass0",Vector2(6.1,-15.7),.84],[.072,"flap0",Vector2(6.98,-15.7),1.],[.394,"flap1",Vector2(6.1,-15.7),1.],[.68,"tap",POINTS[3],.9],[2.06,"settle",Vector2(11.56,-20.67),.84],[2.44,"settle",Vector2(13.58,-22.51),.72]]:
			if previous_flight<cue[0] and flight>=cue[0]:
				local_sound(cue[1],p,cue[2],cue[3],11.)
				gap=maxf(gap,.54)
		previous_flight=flight
	var nest=p.distance_to(POINTS[4])
	var chosen=-1
	if nest<3.25 and flight>=2.44:chosen=4
	elif p.y< -23.2:chosen=-1
	elif p.y< -12.2:chosen=3
	elif p.y< -4.3:chosen=2
	elif p.y<4.3:chosen=1
	else:chosen=0
	if zone!=chosen:
		zone=chosen
		answer=-1.
		wait_call=.37 if last_perch!=zone else 4.3
		if zone==4:wait_call=.64
	if zone<0:return
	if answer>=0.:
		answer-=dt
		if answer<=0.:
			local_sound("white1",p,Vector2(13.58,-22.51),.54,5.)
			answer=-1.
			gap=2.9
		return
	wait_call-=dt
	if wait_call>0. or gap>0. or flight>0. and flight<2.81:return
	var loudness=[.9,.74,.77,.74,1.][zone]
	var id=TYPE[zone]
	if zone!=4:id+=str(calls%2)
	else:answer=1.46
	var point=POINTS[zone]
	if zone==3 and flight==0.:point=Vector2(6.4,-15.7)
	local_sound(id,p,point,loudness,9.5 if zone!=4 else 4.)
	calls+=1
	last_perch=zone
	gap=2.42
	wait_call=[9.7,14.3,11.4,16.9,12.6][calls%5]+(5. if zone==4 else 0.)

func motion(p,woods,air,was_air,speed,footfall):
	if air or was_air:
		quiet()
		if not was_air:peak=p.y
		peak=maxf(peak,p.y)
		if not air:
			var key="heavy" if peak-p.y>1.62 else "land"
			if woods and key=="land":
				if p.z>= -10.35 and absf(p.x-5.)<1.13 and p.y>.01:key="bark"
				elif p.y<=.01:key="leaf"
			sound(key,1.16 if woods else 1.)
		return
	if speed<.12:
		quiet()
		return
	# Each half cycle advances a foot. A collision without travel never contributes.
	if footfall:
		var surface="stone"
		if woods:
			surface="earth"
			if p.z< -10.35:surface="stone" if p.x>12 and p.z< -19 and p.z> -22.75 else "earth"
			elif absf(p.x-5.)<1.13 and p.y>.01:surface="wood"
			elif p.y>.01:surface="stone"
		elif p.z>=14.5 and p.z<15.46 and absf(p.x+10.55)<1.:surface="stone"
		elif p.z>0. and (p.y>.1 or (p.x< -3.4 and p.y>.05)):surface="wood"
		var key=surface+str(step_index)
		steps+=1
		if woods and surface=="earth":
			if steps%4==0:key="leaf"
			if next_brush<=0. and ((p.z< -16.8 and p.z> -19.7 and p.x>9.) or (p.z>4.5 and p.z<8.1) or (p.z< -5. and p.z> -8.)):
				sound("grass"+str(steps%2),.60)
				next_brush=1.55
		if surface=="wood" and woods and steps%5==0:key="bark"
		sound(key,1.14 if speed>3.5 else .91)
		step_index=(step_index+1)%3
	moving=true

func trade(v,p,prior,before):
	var key=""
	var point=v.basin.position
	if prior!=v.holder:
		key={"potter":"take","fishmonger":"pass","shade":"place"}.get(v.holder,"")
	elif v.state=="sort" and before<.68 and v.elapsed>=.68:
		key="sort"
		point=v.basket.position
	if key.is_empty():return
	var delta=point-p
	sound(key,1.-smoothstep(2.,11.,delta.length()),clampf(delta.x/9.,-.72,.72))
