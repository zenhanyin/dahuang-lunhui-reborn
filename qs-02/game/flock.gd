extends Node3D
const Bird=preload("res://songbird.gd")
var started:=false
var elapsed:=0.
var launches:=0
var members=[]
var origin:Vector2
var radius:float
var clock:=0.
var still=[]
var chicks=[]
var shapes
var finish

func perch(kind,p,heading,size):
	var b=Bird.new()
	add_child(b)
	b.build(shapes,finish,kind)
	b.position=p
	b.rotation.y=heading
	b.scale=Vector3.ONE*size
	still.append(b)
	return b

func build(props,material,centre,reach,flights):
	origin=centre
	radius=reach
	shapes=props
	finish=material
	for row in flights:
		assert(row.size()==8 and row[7]>0. and row[3]>0.)
		var bird=perch("Snow",row[0],row[5],row[7])
		still.pop_back()
		members.append([bird,row])
	# Keep feet on the upper surface of the branches. Avoid the central cutaway.
	for a in [[6.98,4.515,-8.71,.55],[9.01,4.75,-8.51,-.79],[13.7,4.7,-8.55,.6],[14.5,4.61,-8.63,-.65]]:
		perch("Snow",Vector3(a[0],a[1],a[2]),a[3],1.04)
	perch("Finch",Vector3(3.47,.01,7.4),.67,.94)
	perch("Finch",Vector3(4.13,.01,7.05),-.61,.9)
	perch("Creek",Vector3(6.36,.045,.02),-1.18,.98)
	perch("Creek",Vector3(9.44,.065,-.68),.84,.94)
	for a in [[-.212,.114,1.925,-.84,1.0],[.171,.122,1.918,.38,.87],[.025,-.179,1.996,-.38,1.13]]:
		var c=MeshInstance3D.new()
		c.mesh=props.Young
		c.material_override=material
		add_child(c)
		c.scale=Vector3.ONE*a[4]
		c.position=Vector3(14.06+a[0],a[2],-20.97+a[1])
		c.rotation.y=a[3]
		chicks.append([c,a[2]])

func tick(p,dt):
	clock+=dt
	for i in still.size():still[i].rest(clock,i*2.21)
	for i in chicks.size():
		var a=chicks[i]
		var lift=pow(maxf(0.,cos(clock*1.33+i*2.05)),10.)
		a[0].position.y=a[1]+lift*.082
		a[0].rotation.x=.08*i-lift*.52
	var distance=Vector2(p.x,p.z).distance_to(origin)
	if not started and distance<=radius:
		started=true
		launches+=1
	elapsed=minf(3.,elapsed+dt) if started else 0.
	for i in members.size():
		var b=members[i][0]
		var r=members[i][1]
		var sec=elapsed-r[2]
		if sec<0. or not started:
			b.rest(clock,i*.84)
			if started:b.torso.position.y-=.035*smoothstep(-.11,0.,sec)
			elif i==0:b.torso.position.y-=.035*(1.-smoothstep(radius,radius+.26,distance))
			continue
		var t=clampf(sec/r[3],0.,1.)
		var arc=sin(PI*t)
		var u=t*t*(3.-2.*t)
		b.position=r[0].lerp(r[1],u)+Vector3(0,arc*r[4],.24*sin(TAU*t))
		var bearing=atan2(r[1].x-r[0].x,r[1].z-r[0].z)
		b.rotation.y=lerp_angle(lerp_angle(r[5],bearing,smoothstep(0.,.14,t)),r[6],smoothstep(.8,1.,t))
		if t>=1.:b.rest(clock,i*.84)
		else:b.fly(t,sec,i)


