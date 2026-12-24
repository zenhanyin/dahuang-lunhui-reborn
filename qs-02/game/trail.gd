extends RefCounted

const GATE := Vector2(31.0,-4.5)
const CITY := Vector2(28.4,-4.5)
const EDGE := Vector2(-1,9)
const TREES := Vector2(1.5,9)

static func crosses(forest:bool,p:Vector3) -> bool:
	if forest:return p.x<=EDGE.x and absf(p.z-EDGE.y)<1.25
	return p.x>=GATE.x and absf(p.z-GATE.y)<1.25

static func creek(x:float)->float:
	return .45*sin(.52*x)-.08*(x-8)

static var paths=JSON.parse_string(FileAccess.get_file_as_string("res://fork.bin"))

static func in_hollow(x:float,z:float)->bool:
	var p=Vector2(x,-z)
	if p.distance_squared_to(Vector2(8.19,18.36))<.58:return false
	if p.distance_squared_to(Vector2(14.06,20.97))<.93:return false
	for slab in [Vector2(9.58,17.51),Vector2(11.56,20.67),Vector2(13.99,19.56),Vector2(13.58,22.51)]:
		if p.distance_squared_to(slab)<.47:return false
	for path in paths:
		for i in range(1,path.size()):
			var a=path[i-1]
			var b=path[i]
			var delta=Vector2(b[0]-a[0],b[1]-a[1])
			var q=p-Vector2(a[0],a[1])
			var t=clampf(q.dot(delta)/delta.length_squared(),0.,1.)
			if (q-t*delta).length()<=lerpf(a[2],b[2],t):return true
	return false

static func height(x:float,z:float) -> float:
	if z< -10.35:return 1.12*smoothstep(8.9,12.58,x)*smoothstep(13.,16.45,-z)
	if absf(x-5)<1.13:return .34*clampf((3.2-absf(z-creek(5)))/1.3,0,1)
	if absf(x-10.8)<.88 and absf(z-creek(10.8))<2.117:return .077
	return 0.0

static func free_at(x:float,z:float) -> bool:
	if z< -10.35:return in_hollow(x,z)
	if x< -1.45 or x>14.08 or z>10.96:return false
	if x<1.85:return absf(z-9)<1.165
	if absf(z-creek(x))<2.14:
		if absf(x-5)<=.72:return true
		if absf(x-10.8)>.81:return false
		var dz=z-creek(10.8)
		for i in 4:
			if Vector2(x-[10.75,10.97,10.64,10.89][i],dz-(i-1.5)*1.03).length()<.656:return true
		return false
	if Vector2(x-1.29,z-4.51).length()<1.05:return false
	if Vector2(x-12.92,z-14.04).length()<1.42:return false
	if Vector2(x-1.69,z+6.7).length()<1.53:return false
	if Vector2(x-4.96,z+7.53).length()<1.33:return false
	if Vector2(x-11.35,z+8.52).length()<1.88:return false
	if z< -6.72 and z> -7.89 and x>9.52 and x<12.79:return false
	if z< -8.94 and (x<6.72 or x>9.38):return false
	return true

