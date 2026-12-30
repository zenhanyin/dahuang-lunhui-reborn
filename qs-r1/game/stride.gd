extends RefCounted
# Visual pose only. World-space heel/sole/toe contacts, solved in the actor's frame.
const HIP=.78
const OFFSET=.123
const THIGH=.366
const SHIN=.309
const ANKLE=.105
const TOE=.194
const HEEL=-.114
const WALK=.68
const RUN=1.055
const SOLE=.004
var legacy:=false
var limbs=[]
var coat
var sleeves=[]
var drive:=0.
var head_nod:=0.
var activity:=0.
# Chest moves from the belt up. All rigid accessories follow the same
# transform, while the trousers and planted soles stay in actor space.
func carriage(s,dt,speed,step,up,air):
	var ground_motion=not flight and speed>.12 and not legacy
	if dt<=0.:
		activity=0.
		drive=0.
	activity=move_toward(activity,1. if ground_motion else 0.,dt*7.)
	drive=move_toward(drive,running if ground_motion else 0.,dt*6.5)
	var r=smoothstep(0.,1.,drive)
	var w=smoothstep(0.,1.,activity)
	var forward=.036*w+.204*r
	var twist=-step*(.078+.093*r)*w
	var chest=Basis(Vector3.RIGHT,forward)*Basis(Vector3.UP,twist)
	var belt=Vector3.UP*HIP
	var origin=belt-chest*belt+Vector3.UP*up
	var mount=Transform3D(chest,origin)
	coat.set_shader_parameter("chest",chest)
	s.study.neck.transform=mount
	s.pieces.silk.position=mount*s.PIVOTS.silk
	s.study.silk_b.position=s.pieces.silk.position
	s.pieces.head.position=mount*s.PIVOTS.head
	head_nod=.073*r+.012*w
	for j in 2:
		var side=2*j-1
		var key="arm"+str(side)
		var m=s.pieces[key]
		var swing=step*side
		m.position=mount*s.PIVOTS[key]
		var back=.065*w+.485*r
		var angle=back-swing*lerpf(1.11,lerpf(.79,.974,r),w)+air*.42
		var reach=r*smoothstep(.08,.69,swing)
		var tuck=.069*w+.107*r+.125*reach
		m.basis=Basis(Vector3.UP,twist*.38-.178*side*reach)*Basis(Vector3.RIGHT,angle+.084*reach)*Basis(Vector3.BACK,side*(air*.82-tuck))
		var curl=.15*w+r*(1.087+.038*swing)
		sleeves[j].set_shader_parameter("elbow",Vector2(cos(curl),-sin(curl)))

var planted=[false,false]
var ground=[Vector3.ZERO,Vector3.ZERO]
var forward=[Vector3.BACK,Vector3.BACK]
var slope=[0.,0.]
var pivot=[0.,0.]
var anchors=[Vector3.ZERO,Vector3.ZERO]
var feet=[Vector3.ZERO,Vector3.ZERO]
var pitch=[0.,0.]
var yaw=[0.,0.]
var source=[Vector3.ZERO,Vector3.ZERO]
var bank=[0.,0.]
var turn=[0.,0.]
var age=[0.,0.]
var cycle:=.5
var moving:=false
var flight:=false
var air_time:=0.
var land_time:=1.
var stop_time:=1.
var running:=0.
var lead:=0
var contact:=-1
var lift:=0.
var arm:=0.
var floating:=0.
var air_motion:=0.
var launch_leg:=0
var landing:=false
var jumps=0
var hits=0
var stamps=[0,0]
var reset_pose:=true
var grade:=0.
var reach_scale:=1.
var turn_rate:=0.
var last_heading:=0.

func setup(s):
	for i in 2:
		var leg=[]
		for key in ["Breeches","Calf","StrideBoot"]:
			leg.append(s.study.part(s.study.skin,key,s))
		limbs.append(leg)
	for side in [-1,1]:
		var sleeve=s.shades[0].duplicate()
		s.pieces["arm"+str(side)].material_override=sleeve
		sleeves.append(sleeve)
		s.shades.append(sleeve)
	coat=s.shades[0].duplicate()
	s.pieces.body.material_override=coat
	s.shades.append(coat)
	show_set(s)

func show_set(s):
	for i in 2:
		s.pieces["leg"+str(2*i-1)].visible=legacy
		for m in limbs[i]:m.visible=not legacy
	coat.set_shader_parameter("open_hem",Vector2.ZERO)
	reset_pose=true

func home(i):
	return Vector3((i*2-1)*OFFSET,ANKLE,0.)

func save_pose():
	for i in 2:
		source[i]=feet[i]
		bank[i]=pitch[i]
		turn[i]=yaw[i]

func reset():
	for i in 2:
		feet[i]=home(i)
		pitch[i]=0.
		yaw[i]=0.
		pivot[i]=0.
		age[i]=0.
		planted[i]=false
	cycle=.5
	lead=0
	flight=false
	moving=false
	running=0.
	land_time=1.
	stop_time=1.
	arm=0.
	lift=0.
	air_time=0.
	floating=0.
	grade=0.
	reach_scale=1.
	reset_pose=false

func surface(s,at):
	var h=s.height(at.x,at.z)
	# Don't pull a leg onto an adjacent roof or over a cliff.
	return h if absf(h-s.actor.position.y)<.275 else s.actor.position.y

func pin(s,i,ahead):
	var fw=s.actor.basis.z
	var p=s.actor.to_global(Vector3(home(i).x,0.,ahead))
	pin_at(s,i,p,fw)

func pin_at(s,i,p,fw):
	p.y=surface(s,p)
	var front=surface(s,p+fw*TOE)
	var rear=surface(s,p+fw*HEEL)
	var plane=clampf((front-rear)/(TOE-HEEL),-.47,.47)
	slope[i]=-atan(plane)
	p.y=maxf(p.y,maxf(front-plane*TOE,rear-plane*HEEL))
	ground[i]=p
	forward[i]=fw
	planted[i]=true
	stamps[i]+=1

func support(s,i,t):
	# Roll around the heel and then the toe. A raised heel is not a sliding toe.
	var toe=smoothstep(.61,1.,t)
	var heel=1.-smoothstep(0.,.18,t)
	var rot=toe*lerpf(.39,.57,running)-.106*heel
	var z=TOE if toe>0 else (HEEL if heel>0 else 0.)
	var base=ground[i]+forward[i]*(cos(slope[i])*z)-Vector3.UP*(sin(slope[i])*z)
	anchors[i]=base
	pivot[i]=z
	pitch[i]=slope[i]+rot
	yaw[i]=angle_difference(s.actor.rotation.y,atan2(forward[i].x,forward[i].z))
	var foot=base+Basis(Vector3.UP,s.actor.rotation.y+yaw[i])*(Basis(Vector3.RIGHT,pitch[i])*Vector3(0,ANKLE-SOLE,-z))
	feet[i]=s.actor.to_local(foot)

func release(i):
	planted[i]=false
	source[i]=feet[i]
	bank[i]=pitch[i]
	turn[i]=yaw[i]
	pivot[i]=0.

func swing(s,i,t,remaining):
	var r=running
	# Heel folds under the thigh, then the knee carries the foot through.
	var f=smoothstep(.12,.94,t)
	var reach=lerpf(.31,.284,r)*reach_scale
	# Reach just ahead of the contact and decelerate the sole in world space.
	var advance=remaining*smoothstep(.72,.97,t)*(1.-turn_rate)
	var next=home(i)+Vector3(0.,.007,reach+advance)
	var dst=s.actor.to_global(next)
	next.y+=surface(s,dst)-s.actor.position.y
	var v=source[i].lerp(next,f)
	# Keep the high heel behind the knee. Lower it before the tunic
	# has to clear the knee, and ease off the forward arc before landing.
	var release_curve=smoothstep(.39,.695,t)
	var fold=sin(PI*pow(t,.79))*(1.-.282*r*release_curve)
	v.y+=fold*lerpf(.081,.337,r)
	v.z-=sin(t*PI)*lerpf(.046,.14,r)+r*lerpf(.118,.022,release_curve)*sin(TAU*t)
	var roll=lerpf(bank[i],-.095-atan(grade),smoothstep(.23,.88,t))+fold*lerpf(.17,.74,r)
	pitch[i]=roll
	yaw[i]=lerpf(turn[i],0.,smoothstep(0.,.77,t))
	var floor_here=surface(s,s.actor.to_global(v))-s.actor.position.y
	v.y=maxf(v.y,floor_here+(ANKLE-SOLE)*cos(roll)+maxf(TOE*sin(roll),HEEL*sin(roll)))
	feet[i]=v

# A change of travel turns the root much faster than the next ordinary stride.
# Carry the last sole contact in world space only through the weight exchange.
var previous_pose:=Transform3D.IDENTITY
var travel:=Vector3.ZERO
var exchange:=0.
var span:=0.
var fixed_point:=Vector3.ZERO
var fixed_end:=0.
var airborne_start:=Vector3.ZERO
var free_start:=Vector3.ZERO
var free_roll:=0.
var free_heading:=0.
var phase_start:=0.
var airborne_turn:=false
var last_step:=1.

func begin_exchange(s,dir,speed,dt):
	var score=INF
	for i in 2:
		var z=TOE if pitch[i]>0. else HEEL
		if pitch[i]==0.:
			z=HEEL if feet[i].z>.12 else 0.
		var shoe=Basis(Vector3.UP,yaw[i])*Basis(Vector3.RIGHT,pitch[i])
		var at=previous_pose*(feet[i]+shoe*Vector3(0.,SOLE-ANKLE,z))
		var hip=s.actor.position+dir*speed*dt*2.+Vector3.UP*(at.y-s.actor.position.y)
		var cost=at.distance_to(hip)+maxf(0.,sole_gap(i))*4.+(0. if planted[i] else .04)
		if cost<score:
			score=cost
			lead=i
			fixed_point=at
			fixed_end=z
	airborne_turn=exchange<=0. and not planted[0] and not planted[1] and running>.5 and minf(sole_gap(0),sole_gap(1))>.005
	if airborne_turn:
		# The trailing running boot is already on the new side of the body.
		lead=0 if (previous_pose.basis*(feet[0]-feet[1])).dot(dir)<0. else 1
	airborne_start=previous_pose*feet[lead]
	var b=1-lead
	var amplitude=lerpf(.46,.69,running)*(1. if lead==0 else -1.)
	phase_start=acos(clampf(arm/amplitude,-1.,1.))/PI-.035
	fixed_point.y=surface(s,fixed_point)
	free_start=previous_pose*feet[b]
	free_roll=pitch[b]
	free_heading=last_heading+yaw[b]
	span=lerpf(.066,.049,running)
	exchange=span
	planted[b]=false
	moving=true

func turn_step(s,dir,speed,dt,length):
	var a=lead
	var b=1-a
	var q=s.actor.rotation.y
	# Roll the load towards the new heading around one shoe contact, never
	# translating that contact. Limit the reach before the hips cross it.
	var angle=atan2(dir.x,dir.z)
	var facing=lerp_angle(q,angle,.34)
	var ankle=fixed_point+Basis(Vector3.UP,facing)*(Basis(Vector3.RIGHT,pitch[a])*Vector3(0.,ANKLE-SOLE,-fixed_end))
	var v=s.actor.to_local(ankle)
	var reach=Vector2(v.x-home(a).x,v.z).length()
	exchange=maxf(0.,exchange-dt)
	if airborne_turn:
		v=s.actor.to_local(airborne_start).lerp(home(a)+Vector3(0.,.075,-.21),smoothstep(0.,span,span-exchange))
	elif reach>.405:
		exchange=0.
	var t=smoothstep(0.,1.,1.-exchange/span)
	var next=Basis(Vector3.UP,angle)
	var ahead=lerpf(.19,.21,running)-.115*(1.-smoothstep(.05,.6,phase_start))
	var entry=(lerpf(.31,.284,running)-ahead)/length
	cycle=lerpf(phase_start,.93-entry,t)
	var target=s.actor.position+dir*(ahead+exchange*speed)+next.x*home(b).x
	target.y=surface(s,target)+ANKLE-SOLE
	var foot=free_start.lerp(target,t)
	var local=s.actor.to_local(foot)
	local.y+=.044*sin(PI*t)
	yaw[b]=angle_difference(q,lerp_angle(free_heading,angle,t))
	pitch[b]=lerpf(free_roll,0.,t)
	feet[b]=local
	feet[b].y+=maxf(0.,surface(s,foot)-s.actor.position.y-sole_gap(b))
	pivot[b]=0.
	feet[a]=v
	if airborne_turn:feet[a].y+=maxf(0.,.012-sole_gap(a))
	yaw[a]=0. if airborne_turn else angle_difference(q,facing)
	planted[a]=not airborne_turn
	pivot[a]=fixed_end
	anchors[a]=fixed_point
	if exchange<=0.:
		# Finish the short catch before restarting the ordinary alternating step.
		lead=b
		var heading=Vector3.BACK.rotated(Vector3.UP,lerp_angle(q,angle,.64))
		pin_at(s,b,target,heading)
		cycle=entry
		support(s,b,.32)
		age[b]=cycle
		if reach>.39 and not airborne_turn:
			var offset=feet[a]-home(a)
			var trim=Vector2(offset.x,offset.z).limit_length(.335)
			feet[a].x=home(a).x+trim.x
			feet[a].z=trim.y
		release(a)
		age[a]=1.+cycle
		if last_step>=.15:contact=b

func stride(s,speed,dt,just_landed):
	var distance=speed*dt
	var r=running
	var fw=s.actor.basis.z
	var pos=s.actor.position
	var slope_a=(surface(s,pos+.44*fw)-surface(s,pos-.44*fw))/.88
	grade=move_toward(grade,slope_a,dt*4.6)
	var corner=smoothstep(.085,.54,absf(angle_difference(last_heading,s.actor.rotation.y)))
	turn_rate=maxf(corner,move_toward(turn_rate,0.,dt*6.))
	reach_scale=(1.-.28*smoothstep(.08,.44,absf(grade)))*(1.-.68*turn_rate)
	var stride_length=lerpf(WALK,RUN,r)*(1.-.28*smoothstep(.08,.44,absf(grade)))
	var duration=lerpf(1.055,.682,r)-.12*smoothstep(.15,.44,grade)
	var reach=lerpf(.31,.284,r)*reach_scale
	var dir=(s.actor.position-previous_pose.origin).slide(Vector3.UP).normalized()
	if not just_landed and dir.length_squared()>.5:
		var prior=travel if travel!=Vector3.ZERO else previous_pose.basis.z
		if dir.dot(prior)<.35 and (moving or stop_time<.4 or travel!=Vector3.ZERO):
			begin_exchange(s,dir,speed,dt)
	travel=dir
	if exchange>0.:
		turn_step(s,dir,speed,dt,stride_length)
	else:
		if not moving or just_landed:
			lead=launch_leg if just_landed else (0 if feet[0].z>=feet[1].z else 1)
			cycle=0. if just_landed else .47
			var z=.164 if just_landed else 0.
			var reuse=false
			if not just_landed and stop_time<.4:
				# A new command interrupts settling immediately, using the loaded foot.
				lead=support_leg if stop_time<transfer_at else 1-support_leg
				reuse=planted[lead]
				if reuse:
					# Keep the actual world contact when interrupting a stop, even if
					# the root has already advanced by a frame in the new direction.
					var loaded_dir=stopped_at.basis*Vector3.BACK.rotated(Vector3.UP,yaw[lead])
					var local=feet[lead]+Basis(Vector3.UP,yaw[lead])*(Basis(Vector3.RIGHT,pitch[lead])*Vector3(0.,SOLE-ANKLE,pivot[lead]))
					var point=stopped_at*local
					forward[lead]=loaded_dir
					slope[lead]=rest_plane(s,lead,feet[lead].z).y
					ground[lead]=point-loaded_dir*(pivot[lead]*cos(slope[lead]))+Vector3.UP*(pivot[lead]*sin(slope[lead]))
					z=s.actor.to_local(ground[lead]).z
				else:z=clampf(feet[lead].z,-.22,.24)
				cycle=clampf((reach-z)/stride_length,.12,duration-.04)
			release(1-lead)
			if not reuse:pin(s,lead,z)
			age[lead]=cycle
			age[1-lead]=1.+cycle
			moving=true
		else:
			cycle+=distance/stride_length
			if cycle>=1.:
				cycle-=1.
				lead=1-lead
				pin(s,lead,reach-cycle*stride_length)
				contact=lead
				age[lead]=cycle
		for i in 2:
			var u=cycle+(0. if i==lead else 1.)
			if planted[i]:
				var rel=s.actor.to_local(ground[i])-home(i)
				var pivot_turn=forward[i].dot(s.actor.basis.z)<.66
				if u>=duration or rel.length()>.49 or pivot_turn:
					# Re-evaluate the old world anchor *after* the root turn before lifting.
					support(s,i,minf(u/duration,1.))
					release(i)
					age[i]=u
			if planted[i]:
				support(s,i,u/duration)
			else:
				swing(s,i,clampf((u-age[i])/maxf(.15,2.-age[i]),0.,1.),(2.-u)*stride_length)
	var walk_y=-.058+.044*sin(cycle*PI)
	var run_y=-.051-.038*sin(clampf(cycle/.66,0.,1.)*PI)+.039*sin(PI*clampf((cycle-.66)/.34,0.,1.))
	lift=lerpf(walk_y,run_y,r)
	arm=(1. if lead==0 else -1.)*cos(PI*(cycle+.035))*lerpf(.46,.69,r)

# An interrupted stride transfers weight before the old support foot can lift.
var stopped_at:=Transform3D.IDENTITY
var support_leg:=0
var touchdown:=0.
var transfer_at:=0.
var air_reach:=0.
var first_fixed:=false
var settle_to=[0.,0.]

func sole_gap(i):
	return feet[i].y-(ANKLE-SOLE)*cos(pitch[i])-maxf(TOE*sin(pitch[i]),HEEL*sin(pitch[i]))

func start_stop(just_landed):
	save_pose()
	moving=false
	stop_time=0.
	support_leg=lead
	if just_landed:
		support_leg=launch_leg
	elif not planted[lead]:
		support_leg=1-lead if planted[1-lead] or sole_gap(1-lead)<sole_gap(lead) else lead
	first_fixed=planted[support_leg] and not just_landed
	var delay=clampf(sole_gap(support_leg)/2.4,.016,.05)
	touchdown=0. if first_fixed or just_landed else delay
	transfer_at=touchdown+(.13 if just_landed else .115)
	for i in 2:
		var v=feet[i].z
		settle_to[i]=v if first_fixed and i==support_leg else clampf(v,-.24,.245)
		if just_landed:
			settle_to[i]=(.164 if i==support_leg else -.139)*air_reach
		if not first_fixed or i!=support_leg:planted[i]=false

func rest_plane(s,i,z):
	var at=s.actor.to_global(Vector3(home(i).x,0.,z))
	var front=surface(s,at+s.actor.basis.z*TOE)
	var rear=surface(s,at+s.actor.basis.z*HEEL)
	var angle=-atan(clampf((front-rear)/(TOE-HEEL),-.47,.47))
	var y=maxf(surface(s,at),maxf(front+sin(angle)*TOE,rear+sin(angle)*HEEL))
	return Vector2(y-s.actor.position.y,angle)

func settle_foot(s,i,amount,z,clearance):
	var plane=rest_plane(s,i,z)
	var to=home(i)
	to.z=z
	to.y=plane.x+(ANKLE-SOLE)*cos(plane.y)
	pitch[i]=lerpf(bank[i],plane.y,amount)
	yaw[i]=lerpf(turn[i],0.,amount)
	feet[i]=source[i].lerp(to,amount)
	# Use the lowest sole endpoint during the roll so neither toe nor heel sinks.
	var floor_y=plane.x+(ANKLE-SOLE)*cos(pitch[i])+maxf(TOE*(sin(pitch[i])-sin(plane.y)),HEEL*(sin(pitch[i])-sin(plane.y)))
	feet[i].y=maxf(feet[i].y,floor_y)+clearance
	pivot[i]=0.
	planted[i]=amount>=1.

func relax(s,dt,just_landed):
	if moving or just_landed:
		stopped_at=s.actor.transform
		start_stop(just_landed)
	var prior=stop_time
	stop_time+=dt
	var a=support_leg
	var b=1-a
	if stop_time<.4:
		if not first_fixed and prior<transfer_at:
			var fall=1. if touchdown==0. else smoothstep(0.,touchdown,stop_time)
			settle_foot(s,a,fall,settle_to[a],0.)
		var catch=smoothstep(touchdown,transfer_at,stop_time)
		var tiny=absf(source[b].z)<.015 and absf(bank[b])<.05
		var arc=0. if tiny or source[b].y>ANKLE+.02 else .022*sin(PI*catch)
		settle_foot(s,b,catch,0.,arc)
		if stop_time>=transfer_at:
			if prior<transfer_at:
				source[a]=feet[a]
				bank[a]=pitch[a]
				turn[a]=yaw[a]
			var close=smoothstep(transfer_at+.017,transfer_at+.169,stop_time)
			var height=minf(.041,absf(source[a].z)*.21)
			if close>0.:
				settle_foot(s,a,close,0.,height*sin(PI*close))
			else:planted[a]=true
	else:
		# Preserve the original relaxed stance and the existing idle clearance.
		for i in 2:
			var plane=rest_plane(s,i,0.)
			feet[i]=home(i)+Vector3.UP*(plane.x-SOLE*smoothstep(0.,.08,.48-stop_time))
			pitch[i]=plane.y
			yaw[i]=0.
			planted[i]=false
	arm=move_toward(arm,0.,dt*5.6)
	lift=move_toward(lift,0.,dt*.94)

func jump_pose(s,dt,speed):
	if not flight:
		save_pose()
		launch_leg=1-lead if moving else 0
		air_motion=clampf(speed/3.,0.,1.)
		air_reach=air_motion
		flight=true
		air_time=0.
		for i in 2:planted[i]=false
		jumps+=1
	air_time+=dt
	var rise=smoothstep(0.,.185,air_time)
	var above=maxf(0.,s.actor.position.y-s.height(s.actor.position.x,s.actor.position.z))
	var extend=1.-smoothstep(.05,.86,above) if s.vertical_speed<0. else 0.
	# Let the launch momentum decay over several frames. A late key-up
	# keeps the legs split through contact instead of zeroing reach in midair.
	var goal=air_motion*(.46 if speed<.12 else 1.)
	air_reach=move_toward(air_reach,goal,dt*2.25)
	var blend=rise*(1.-extend)
	for i in 2:
		var front=i==launch_leg
		var v=Vector3(0,.154,-.072).lerp(Vector3(0,.233,.135) if front else Vector3(0,.21,-.349),air_motion)
		var reach=(.164 if front else -.139)*air_reach
		var aim=home(i)+v.lerp(Vector3(0,0.,reach),extend)
		feet[i]=source[i].lerp(aim,maxf(rise,extend))
		pitch[i]=lerpf(bank[i],lerpf(.28,.06 if front else .83,air_motion)*(1.-extend),maxf(rise,extend))
		yaw[i]=lerpf(turn[i],0.,rise)
	arm=lerpf(arm,(1. if launch_leg==0 else -1.)*.51*air_motion,dt*17.)
	lift=lerpf(lift,-.015-.043*extend,dt*23.)
	floating=blend

func link(m,a,b,length):
	var delta=b-a
	m.position=a
	m.basis=Basis(Quaternion(Vector3.DOWN,delta.normalized()))*Basis.from_scale(Vector3(1.,delta.length()/length,1.))

func solve(i,up):
	var hip=Vector3(home(i).x,HIP+up,0.)
	# An unweighted foot clears the edge rather than stretching the shin down to it.
	if not planted[i]:
		var delta=feet[i]-hip
		var max_drop=sqrt(maxf(.08,pow(THIGH+SHIN,2)-delta.x*delta.x-delta.z*delta.z))
		feet[i].y=maxf(feet[i].y,hip.y-max_drop)
	var v=feet[i]-hip
	var d=maxf(.001,v.length())
	var axis=v/d
	var pole=(Vector3.BACK-axis*axis.z).normalized()
	var along=(d*d+THIGH*THIGH-SHIN*SHIN)/(2.*d)
	var knee=hip+axis*along+pole*sqrt(maxf(.0004,THIGH*THIGH-along*along))
	link(limbs[i][0],hip,knee,THIGH)
	link(limbs[i][1],knee,feet[i],SHIN)
	limbs[i][2].transform=Transform3D(Basis(Vector3.UP,yaw[i])*Basis(Vector3.RIGHT,pitch[i]),feet[i])
	return clampf((knee.z-.055)*.85,-.16,.245)

func update(s,speed,dt):
	if dt<=0. or reset_pose:
		reset()
		previous_pose=s.actor.transform
		travel=Vector3.ZERO
		last_step=1.
		exchange=0.
		last_heading=s.actor.rotation.y
		turn_rate=0.
	contact=-1
	landing=false
	floating=0.
	running=move_toward(running,clampf((speed-2.5)/2.3,0.,1.),dt*6.)
	last_step+=dt
	if s.airborne or speed<=.12:exchange=0.
	if s.airborne:
		travel=Vector3.ZERO
		jump_pose(s,dt,speed)
	else:
		landing=flight
		if landing:
			hits+=1
			land_time=0.
			flight=false
		else:land_time+=dt
		if speed>.12:stride(s,speed,dt,landing)
		else:relax(s,dt,landing)
	if contact>=0:last_step=0.
	previous_pose=s.actor.transform
	last_heading=s.actor.rotation.y
	var up=lift
	if not flight:
		up-=.025*smoothstep(.15,.42,absf(grade))*minf(1.,speed)
	if land_time<.23 and not flight:
		up-=.084*(smoothstep(0.,.064,land_time)-smoothstep(.064,.23,land_time))
	for i in 2:
		if planted[i] or (not moving and not flight and stop_time<.4):
			var v=feet[i]-home(i)
			var limit=sqrt(maxf(.22,pow(THIGH+SHIN,2)-v.x*v.x-v.z*v.z))
			up=minf(up,feet[i].y+limit-HIP-.004)
	up=maxf(-.157,up)
	coat.set_shader_parameter("open_hem",Vector2(solve(0,up),solve(1,up)))
	return [arm,up,floating,running]

func evidence(s):
	var data=[legacy,flight,contact,landing,cycle,lead,arm,lift,running,jumps,hits]
	for i in 2:
		var m=limbs[i][2]
		var toe=m.to_global(Vector3(0,SOLE-ANKLE,TOE))
		var heel=m.to_global(Vector3(0,SOLE-ANKLE,HEEL))
		var at=m.to_global(Vector3(0,SOLE-ANKLE,pivot[i]))
		data.append([planted[i],stamps[i],pivot[i],at.x,at.y,at.z,toe.y,heel.y,limbs[i][1].position.z,pitch[i]])
	return data
