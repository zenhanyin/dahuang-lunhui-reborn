extends RefCounted
const Rules=preload("res://dialogue_rules.gd")
const Copy=preload("res://lines.gd")
const Locals=preload("res://locals.gd")
var locals=Locals.new()
var sample:=false
var heard={}
var last_step:=""
var remaining:=0.
var cue={}
var bubble:=""
var speaker:=-1
var talker:=-1
var nearby=[]
var target:=-1
var options=[]
var selected:=0
var fish_word=""
var fish_state=0
var order=0
var present_fish=false
var resting_arm=Vector3.ZERO
var yielded=0.
var answer:=""
var original_yaw:=0.
var original_head:=Vector3.ZERO
var glance:=0.
var listening:=0.
var presented:=""
var line_text=Copy.TEXT.duplicate()

func clear_cue():
	remaining=0.
	bubble=""
	cue={}
	speaker=-1
	listening=0.

func is_visitor(v,i):
	return i>=v.pair.size()

func entry(v,i):
	return Locals.Book.PEOPLE[i-v.pair.size()]

func node(v,i):
	return locals.bodies[i-v.pair.size()] if is_visitor(v,i) else v.pair[i].body

func title(v,i):
	return entry(v,i).name if is_visitor(v,i) else v.Cast.NAMES[v.ROLES[i]]

func words(v,i):
	return entry(v,i).copy if is_visitor(v,i) else line_text

func finish(v):
	if talker<0:return
	if is_visitor(v,talker):
		node(v,talker).rotation.y=entry(v,talker).yaw
		locals.quiet=1.6
	else:
		var a=v.pair[talker]
		a.body.rotation.y=original_yaw
		a.head.rotation=original_head
		if talker==0:
			a.arms[1].rotation=resting_arm
			present_fish=false
			yielded=0.
		v.set_interrupted(false)
	talker=-1
	sample=false
	options.clear()
	answer=""
	selected=0

func leave(v):
	finish(v)
	clear_cue()
	locals.clear_pending()
	nearby.clear()
	target=-1
	last_step=v.state

func restart(v):
	leave(v)
	heard.clear()
	locals.reset()
	last_step=""

func distance_to_vendor(v,i,player):
	return player.distance_to(node(v,i).position)

# Enter the open frontage, never from behind the awning, roofs or north through-road.
func at_front(v,p,cam):
	if p.y>.1 or p.x<14.3 or p.z<.25 or p.z>5.95:return false
	if distance_to_vendor(v,0,p)>Rules.HEARING or not visible_here(v,0,cam):return false
	if cam==null:return true
	var chest=screen(cam,node(v,0).position+Vector3.UP*.92)
	return chest[0]>=.05 and chest[0]<=.95 and chest[1]>=.1 and chest[1]<=.935

func street_voice(v):
	return is_visitor(v,speaker) and entry(v,speaker).has("group")

func start_neighbor(v,i):
	clear_cue()
	speaker=v.pair.size()+i
	var e=entry(v,speaker)
	locals.consume(e)
	cue=e.cue
	remaining=cue.seconds

func tick(v,player,dt,allow,cam=null,can_hear=true):
	locals.update_departures(player,dt,heard)
	if talker>=0:
		last_step=v.state
		if distance_to_vendor(v,talker,player)>Rules.LEAVE:
			finish(v)
		else:
			face(v,player,dt)
			return
	if allow and not v.started and at_front(v,player,cam):
		if is_visitor(v,speaker):clear_cue()
		v.arrive()
	nearby.clear()
	if allow:
		for i in v.pair.size()+locals.bodies.size():
			if distance_to_vendor(v,i,player)>Rules.REACH:continue
			if is_visitor(v,i) and entry(v,i).has("group") and not locals.in_sight(i-v.pair.size(),cam):continue
			nearby.append(i)
	if not nearby.has(target):
		target=-1
		for i in nearby:
			if target<0 or distance_to_vendor(v,i,player)<distance_to_vendor(v,target,player):target=i
	if last_step!=v.state:
		last_step=v.state
		if Rules.CUES.has(last_step) and (not is_visitor(v,speaker) or street_voice(v)):
			clear_cue()
			cue=Rules.CUES[last_step]
			remaining=cue.seconds
			speaker=v.ROLES.find(cue.who)
	# The independent monologue starts once, only when within range and in view.
	var visitor=-1 if (remaining>0. and not bubble.is_empty() and not is_visitor(v,speaker)) else (locals.poll(player,dt) if can_hear else -1)
	if visitor>=0:
		var index=v.pair.size()+visitor
		var book=entry(v,index)
		if visible_here(v,index,cam):
			clear_cue()
			cue=book.cue
			remaining=cue.seconds
			speaker=index
			locals.shown[book.id]=true
	if not can_hear:
		# Help and active stories cover captions. Discard the current line;
		# never resume an expired line or credit unseen speech.
		clear_cue()
		return
	if street_voice(v) and (locals.blocked or not locals.in_sight(speaker-v.pair.size(),cam)):
		clear_cue()
		locals.quiet=1.3
	if remaining<=0 and visitor<0 and allow and not (v.started and v.state!="done" and distance_to_vendor(v,0,player)<6.):
		var next=locals.neighbor(player,cam)
		if next>=0:start_neighbor(v,next)
	if remaining<=0:return
	remaining-=dt
	if remaining<=0:
		if street_voice(v):
			var neighbor=entry(v,speaker)
			var second=speaker+1
			if cue.has("pair") and locals.in_sight(second-v.pair.size(),cam) and distance_to_vendor(v,second,player)<=cue.radius:
				start_neighbor(v,second-v.pair.size())
				return
			if not cue.has("pair"):locals.completed[neighbor.group]=true
			locals.quiet=1.8
		clear_cue()
		return
	if not visible_here(v,speaker,cam) or distance_to_vendor(v,speaker,player)>cue.get("radius",Rules.HEARING):
		if street_voice(v):locals.quiet=1.8
		if is_visitor(v,speaker) or not bubble.is_empty():clear_cue()
		listening=0.
		return
	if remaining<.5 and bubble.is_empty():return
	bubble=words(v,speaker)[cue.line]
	if not cue.has("topic"):return
	# Wait for the browser to receive the matching line before counting.
	if OS.has_feature("web") and (presented!=bubble or not JavaScriptBridge.eval("!document.hidden",true)):
		listening=0.
		return
	listening+=dt
	if listening+0.000001>=cue.get("listen",Rules.LISTEN_SECONDS) and cue.has("topic"):heard[cue.topic]=true

func visible_here(v,i,cam):
	if cam==null:return true
	var at=screen(cam,node(v,i).position+Vector3.UP*1.93)
	return at[0]>=0 and at[0]<=1 and at[1]>=.11 and at[1]<=.94

func begin(v):
	talker=target
	clear_cue()
	if is_visitor(v,talker):
		var book=entry(v,talker)
		locals.shown[book.id]=true
		locals.consume(book)
		answer=book.opening
		for row in book.rows:
			if not row.has("requires") or heard.has(row.requires):options.append(row)
	else:
		var a=v.pair[talker]
		original_yaw=a.body.rotation.y
		original_head=a.head.rotation
		if talker==0:resting_arm=a.arms[1].rotation
		v.set_interrupted(true)
		set_rows(v)

func set_rows(v):
	options.clear()
	selected=0
	var role=v.ROLES[talker]
	if role=="fishmonger" and fish_word!="":
		line_text["two_fish"]=fish_word
		options.append({"text":"two_fish"})
		if fish_state==0:
			line_text["choose_fish"]="今儿我自己挑。"
			options.append({"text":"choose_fish"})
	for row in Rules.CHOICES[role]:
		if not row.has("requires") or heard.has(row.requires):options.append(row)
	answer=Rules.greeting(role,v)
	if role=="fishmonger" and fish_state>0:
		answer="home_fish"
		line_text[answer]=["","来了？你那两条我给你留着呢。","路上慢点儿，别把水洒了。","你阿姊最怕鱼刺，我可记着呢。"][fish_state]
	glance=.9 if answer=="fish_after" else 0.

func face(v,player,dt):
	if is_visitor(v,talker):
		var body=node(v,talker)
		var toward=player-body.position
		body.rotation.y=lerp_angle(body.rotation.y,atan2(toward.x,toward.z),1.-exp(-11.*dt))
		return
	var a=v.pair[talker]
	var p=a.body.position
	var look_at_bowl=glance>0
	glance=maxf(0.,glance-dt)
	var d=(v.basin.position if look_at_bowl else player)-p
	var facing=atan2(d.x,d.z)
	var weight=1.-exp(-11.*dt)
	# Keep hands and the dish aligned even if interrupted mid-handover.
	var hands_busy=v.holder==v.ROLES[talker] or v.state in ["offer","accept","set_down","take"]
	if talker==0 and v.state=="take" and (present_fish or yielded>.001):hands_busy=false
	if talker==0 and not hands_busy:
		yielded=lerpf(yielded,1. if present_fish else 0.,1.-exp(-5.6*dt))
		a.arms[1].rotation=resting_arm.lerp(Vector3(-.83,0.,.62),yielded)
	if not hands_busy:a.body.rotation.y=lerp_angle(a.body.rotation.y,facing-.63*yielded,weight)
	var turn=clampf(angle_difference(a.body.rotation.y,facing),-.92,.92)
	a.head.rotation.y=lerpf(a.head.rotation.y,turn,weight)
	a.head.rotation.x=lerpf(a.head.rotation.x,.16 if look_at_bowl else -.28+.24*yielded,weight)

func choose(v,i):
	if i<0 or i>=options.size():return
	selected=i
	var row=options[i]
	if row.text in ["two_fish","choose_fish"]:
		order=2 if row.text=="choose_fish" else 1
		return
	if not row.has("reply"):
		finish(v)
		return
	if is_visitor(v,talker):
		answer=row.reply
		if entry(v,talker).has("group"):
			options.remove_at(i)
			selected=0
		return
	answer=row.after if v.transfers and row.has("after") else row.reply
	glance=.8 if row.text=="ask_basin" and v.transfers else 0.

func key(v,k):
	if talker<0:
		if k==KEY_Q and nearby.size()>1:
			target=nearby[(nearby.find(target)+1)%nearby.size()]
			return true
		if k!=KEY_E or target<0:return false
		begin(v)
		return true
	match k:
		KEY_UP,KEY_DOWN:selected=posmod(selected+(1 if k==KEY_DOWN else -1),options.size())
		KEY_ENTER,KEY_KP_ENTER,KEY_E:choose(v,selected)
		KEY_ESCAPE:finish(v)
		KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT:return false
		KEY_F,KEY_N,KEY_C,KEY_M,KEY_R,KEY_T,KEY_B,KEY_I,KEY_J,KEY_K,KEY_0,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9:
			leave(v)
			return false
		_:
			if k>=600 and k<600+options.size():choose(v,k-600)
	return true

func screen(cam,p):
	var q=cam.unproject_position(p)/cam.get_viewport().get_visible_rect().size
	return [snappedf(q.x,.0005),snappedf(q.y,.0005)]

func model(v,cam,player):
	if talker<0 and bubble.is_empty() and target<0:return {}
	var anchors=[]
	for i in v.pair.size()+locals.bodies.size():anchors.append(screen(cam,node(v,i).position+Vector3.UP*1.93))
	anchors.append(screen(cam,player+Vector3.UP*2.04))
	anchors.append(screen(cam,v.basin.position+Vector3.UP*.3))
	var feet=[]
	for i in v.pair.size()+locals.bodies.size():feet.append(screen(cam,node(v,i).position))
	feet.append(screen(cam,player))
	if talker>=0:
		var lines=words(v,talker)
		return {"anchors":anchors,"feet":feet,"talker":talker,"inPlay":v.holder!="shelf","sample":sample,"name":title(v,talker),"speech":lines[answer],"options":options.map(func(o):return lines[o.text]),"selected":selected}
	return {"anchors":anchors,"feet":feet,"voice":title(v,speaker) if speaker>=0 else "","speaker":speaker,"bubble":bubble,"target":target,"both":nearby.size()>1,
		"name":title(v,target) if target>=0 else ""}
